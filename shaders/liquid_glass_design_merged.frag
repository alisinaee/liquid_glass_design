#version 460 core

// Liquid Glass for shapes that flow into each other: one outline, one rim and one lens for all
// of them. The single glass has its own, cheaper program.

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;      // size of the picture in px. The engine sets it for a backdrop filter.
uniform vec2 uCenter;    // the fragment at the origin of GlassMerge
uniform vec4 uToLocal;   // from fragments to logical px, as two columns
uniform vec2 uOrigin;    // the origin of GlassMerge in the picture
uniform vec4 uToPicture; // from logical px to picture px, as two columns
uniform vec4 uWarp;      // 1 / zoom, bulge, where it bends, twist
uniform vec4 uEdge;      // width, bend, curve, reflection
uniform vec4 uBlur;      // in the middle, on the rim, width of the clearer rim, one device px
uniform vec4 uBody;      // contrast, tint, grain, alpha
uniform vec4 uLight;     // direction, how tight it is, far side
uniform vec4 uRim;       // strength, width, gloss, dark inner edge
uniform vec4 uGlow;      // x, y, radius, strength
uniform vec4 uPrism;     // how far colours part, how clear the thin edge is, blur of the picture, 0
#include "liquid_glass_design_common.glsl"
#include "liquid_glass_design_field.glsl"
uniform sampler2D uPicture;

out vec4 fragColor;

vec3 behind(vec2 p) {
  vec2 uv = (uOrigin + uToPicture.xy * p.x + uToPicture.zw * p.y) / uSize;
  uv = clamp(uv, vec2(0.0), vec2(1.0));
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return texture(uPicture, uv).rgb;
}

float bending(float depth) {
  float t = clamp(1.0 - depth / max(uEdge.x, 0.001), 0.0, 1.0);
  return 1.0 - pow(max(1.0 - pow(t, uEdge.z), 0.0), 1.0 / uEdge.z);
}

void main() {
  vec2 f = FlutterFragCoord().xy;
  vec2 p = uToLocal.xy * (f.x - uCenter.x) + uToLocal.zw * (f.y - uCenter.y);
  float px = uBlur.w;

  // The outline: a smooth union. Beside it, a softer field for the lens and the look of the
  // shapes, which must have no creases where shapes meet inside.
  vec4 outer = joined(p, false);
  float d = outer.x;
  float seen = outer.y;
  vec2 slope = outer.zw;
  float soft = max(uMerge.y, max(uEdge.x * 1.5, 24.0));
  float deepD = 1e5;
  vec2 inner = vec2(0.0);
  vec4 box = vec4(0.0);
  vec4 tint = vec4(0.0);
  float corner = 1.0;
  for (int i = 0; i < GLASS_SHAPES; i++) {
    if (float(i) >= uMerge.x) {
      break;
    }
    vec4 s = uShape[i];
    vec2 q = p - s.xy;
    vec2 away = abs(q) - s.zw;
    // Too far off to change anything.
    if (max(away.x, away.y) > min(deepD, 1e4) + soft) {
      continue;
    }
    vec4 form = uForm[i];
    vec3 b = outline(q, s.zw, clamp(uMerge.z, form.x, min(s.z, s.w)), 2.0);

    // The first shape takes over at once.
    float m = clamp(0.5 + 0.5 * (deepD - b.x) / soft, 0.0, 1.0);
    deepD = mix(deepD, b.x, m) - soft * 0.5 * m * (1.0 - m);
    inner = mix(inner, b.yz, m);
    box = mix(box, s, m);
    vec4 c = uColours[i];
    tint = mix(tint, vec4(c.rgb * c.a, c.a), m);
    corner = mix(corner, form.x, m);
  }
  // Where the slope is flat, d says less than the real distance to the outline.
  float inside = -d / clamp(length(slope), 0.3, 1.0);
  // By the outline the rim and its soft edge need the true distance, or the rim gets thin and
  // breaks where shapes join: how fast d really changes there, from two more looks.
  float edge = inside;
  if (abs(d) < 8.0) {
    float e = max(px, 0.5);
    vec2 rise = vec2(joined(p + vec2(e, 0.0), false).x, joined(p + vec2(0.0, e), false).x) - d;
    edge = -d / clamp(length(rise) / e, 0.3, 2.0);
  }
  float body = clamp(0.5 + edge / px, 0.0, 1.0);
  if (body <= 0.0 || seen <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }

  float deep = smoothstep(0.0, 1.0, inside / max(corner, 1.0));
  float depth = mix(inside, max(-deepD, 0.0), deep);
  // Not made 1 long: where two sides cancel out there is nothing to bend towards, and no seam.
  vec2 n = mix(slope, inner, deep);

  // 1. The face is a lens around the middle of the shape that is here.
  vec2 hb = max(box.zw, vec2(1.0));
  vec2 local = p - box.xy;
  vec2 u = abs(local) / hb;
  float r = min(pow(pow(u.x, 3.0) + pow(u.y, 3.0), 1.0 / 3.0), 1.0);
  float k = uWarp.x * (1.0 - uWarp.y * (1.0 - pow(max(r, 1e-4), uWarp.z)));
  float turn = uWarp.w * (1.0 - r * r);
  vec2 at = local * k;
  at = box.xy + vec2(at.x * cos(turn) - at.y * sin(turn), at.x * sin(turn) + at.y * cos(turn));

  // 2. The rim.
  float t = clamp(1.0 - depth / max(uEdge.x, 0.001), 0.0, 1.0);
  float bent = bending(depth);
  at -= n * bent * uEdge.y;

  // 3. Blur and colours.
  float squeeze = max(abs((bent - bending(depth + px)) * uEdge.y - k * px), k * px);
  float sigma = mix(uBlur.y, uBlur.x, smoothstep(0.0, 1.0, inside / max(uBlur.z, 0.001)));
  sigma = max(sigma, 0.5 * (squeeze - px));
  float reach = 2.0 * sqrt(max(sigma * sigma - uPrism.z * uPrism.z, 0.0));
  float noise = grain(f);
  vec2 way = (at - p) * uPrism.x;
  float parted = smoothstep(0.25, 1.5, length(way));
  vec3 sum = vec3(0.0);
  vec3 all = vec3(0.0);
  for (int i = 0; i < 8; i++) {
    float j = float(i);
    float s = (j + 0.5 + noise * 0.5) / 8.0;
    vec3 w = mix(vec3(1.0), colour(s), parted);
    float ring = reach * sqrt((mod(j * 5.0 + 2.0, 8.0) + 0.5) / 8.0);
    vec2 o = ring * vec2(cos(j * 1.9416), sin(j * 1.9416));
    vec2 q = at + way * (s * 2.0 - 1.0);
    sum += (behind(q + o) + behind(q - o)) * w;
    all += w * 2.0;
  }
  vec3 col = sum / all;

  if (uEdge.w > 0.0) {
    col = mix(col, behind(p + n * (inside * 2.2 + 3.0)), uEdge.w * t * t * t);
  }

  col = mix(vec3(0.5), col, uBody.x);
  float thick = mix(1.0, 1.0 - bent, uPrism.y);
  col = mix(col, vec3(step(0.0, uBody.y)), 1.0 - pow(max(1.0 - abs(uBody.y), 1e-4), thick));
  if (tint.a > 0.001) {
    col = tinted(col, vec4(tint.rgb / tint.a, tint.a));
  }

  // 4. Light.
  // The rim stays bright along a neck, where the slope is flat.
  float facingLight = dot(n / max(length(n), 0.35), uLight.xy);
  float lit = pow(max(facingLight, 0.0), uLight.z) + uLight.w * pow(max(-facingLight, 0.0), uLight.z);
  // All along the outline, strongest towards the light. The soft edge of the body smooths it.
  float line = 1.0 - smoothstep(uRim.y * 0.5, uRim.y * 0.5 + max(uRim.y * 0.6, px), edge);
  float bevel = t * t * t;
  float dark = uRim.w * (1.0 - min(lit, 1.0));
  col *= 1.0 - dark * (line * 0.4 + bevel * 0.45);
  float bright = uRim.x * line * (0.3 + 0.82 * lit) + uRim.z * bevel * lit * 0.6;

  // 5. Touch.
  vec2 g = (p - uGlow.xy) / max(uGlow.z, 1.0);
  bright += uGlow.w * exp(-dot(g, g) * 2.2) * (0.5 + 0.5 * t);
  col = 1.0 - (1.0 - clamp(col, 0.0, 1.0)) * (1.0 - clamp(bright, 0.0, 1.0));

  col = clamp(col + noise * uBody.z, 0.0, 1.0);
  float alpha = body * uBody.w * seen;
  fragColor = vec4(col * alpha, alpha);
}
