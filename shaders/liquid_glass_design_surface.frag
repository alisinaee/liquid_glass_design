#version 460 core

// Liquid Glass. One program for two ways to look through the glass:
//  - as a backdrop filter (Impeller): the engine binds what the screen shows behind it,
//  - as a paint shader (web and Skia): the package binds a picture of the GlassScene.
// Everything is worked out in logical px from the middle of the glass. Two small matrices
// lead from a fragment to there, and from there into the picture. So the glass is right
// wherever it is, at any pixel ratio, and when it is scaled or turned.

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;      // size of the picture in px. The engine sets it for a backdrop filter.
uniform vec2 uCenter;    // the fragment in the middle of the glass
uniform vec4 uToLocal;   // from fragments to logical px, as two columns
uniform vec2 uOrigin;    // the middle of the glass in the picture
uniform vec4 uToPicture; // from logical px to picture px, as two columns
uniform vec4 uBox;       // half width, half height, corner size, corner exponent
uniform vec4 uWarp;      // 1 / zoom, bulge, where it bends, twist
uniform vec4 uEdge;      // width, bend, curve, reflection
uniform vec4 uBlur;      // in the middle, on the rim, width of the clearer rim, one device px
uniform vec4 uBody;      // contrast, tint, grain, alpha
uniform vec4 uLight;     // direction, how tight it is, far side
uniform vec4 uRim;       // strength, width, gloss, dark inner edge
uniform vec4 uGlow;      // x, y, radius, strength
uniform vec4 uTouch;     // x, y, radius, depth
uniform vec4 uWave;      // height, frequency, time, corner size deep inside
uniform vec4 uPrism;     // how far colours part, how clear the thin edge is, blur of the picture, blurred under the glass only
uniform sampler2D uPicture;

out vec4 fragColor;

// Distance to the edge (negative inside) and the direction outwards of a box with continuous corners.
vec3 outline(vec2 d, vec2 h, float r, float n) {
  vec2 side = vec2(d.x < 0.0 ? -1.0 : 1.0, d.y < 0.0 ? -1.0 : 1.0);
  vec2 q = abs(d) - h + r;
  if (q.x <= 0.0 || q.y <= 0.0) {
    return q.x > q.y ? vec3(q.x - r, side.x, 0.0) : vec3(q.y - r, 0.0, side.y);
  }
  float l = pow(pow(q.x, n) + pow(q.y, n), 1.0 / n);
  vec2 g = pow(q / l, vec2(n - 1.0));
  float k = max(length(g), 1e-5);
  return vec3((l - r) / k, g / k * side);
}

float grain(vec2 p) {
  return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))) - 0.5;
}

// The colours in white light, from red to violet. Together they are white again.
vec3 colour(float t) {
  return vec3(1.0 - smoothstep(0.2, 0.62, t) + 0.5 * smoothstep(0.78, 1.0, t),
              smoothstep(0.08, 0.42, t) * (1.0 - smoothstep(0.55, 0.92, t)),
              smoothstep(0.46, 0.8, t));
}

// What lies behind a point of the glass.
vec3 behind(vec2 p) {
  vec2 uv = (uOrigin + uToPicture.xy * p.x + uToPicture.zw * p.y) / uSize;
  uv = clamp(uv, vec2(0.0), vec2(1.0));
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return texture(uPicture, uv).rgb;
}

// The point of the glass that is nearest to p, a little inside the outline. With a shared copy
// the picture is blurred under the glass only.
vec2 within(vec2 p) {
  vec2 h = max(uBox.xy - 1.0, vec2(0.0));
  vec2 c = clamp(p, -h, h);
  float r = uBox.z;
  vec2 q = abs(c) - uBox.xy + r;
  if (q.x > 0.0 && q.y > 0.0) {
    float l = pow(pow(q.x, uBox.w) + pow(q.y, uBox.w), 1.0 / uBox.w);
    float most = max(r - 1.0, 0.0);
    if (l > most) {
      c = sign(c) * (uBox.xy - r + q * (most / l));
    }
  }
  return c;
}

// The same as behind(p), also outside of the glass, where the picture may still be sharp.
vec3 around(vec2 p) {
  if (uPrism.w < 0.5) {
    return behind(p);
  }
  float d = 1.6 * uPrism.z;
  return 0.25 * (behind(p + vec2(d, 0.35 * d)) + behind(p - vec2(d, 0.35 * d)) +
                 behind(p + vec2(-0.35 * d, d)) + behind(p - vec2(-0.35 * d, d)));
}

// How far the edge has bent the light at this depth, 0 on the flat face and 1 on the outline.
float bending(float depth) {
  float t = clamp(1.0 - depth / max(uEdge.x, 0.001), 0.0, 1.0);
  return 1.0 - pow(max(1.0 - pow(t, uEdge.z), 0.0), 1.0 / uEdge.z);
}

void main() {
  vec2 f = FlutterFragCoord().xy;
  vec2 p = uToLocal.xy * (f.x - uCenter.x) + uToLocal.zw * (f.y - uCenter.y);
  vec2 h = uBox.xy;
  float px = uBlur.w;
  vec3 a = outline(p, h, uBox.z, uBox.w);
  float inside = -a.x;
  float body = clamp(0.5 + inside / px, 0.0, 1.0);
  if (body <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }

  // Deep inside a rounder outline takes over, so a wide edge has no creases in its corners.
  vec3 b = outline(p, h, uWave.w, 2.0);
  float deep = smoothstep(0.0, 1.0, inside / max(uBox.z, 1.0));
  float depth = mix(inside, -b.x, deep);
  vec2 n = normalize(mix(a.yz, b.yz, deep) + vec2(1e-5, 0.0));

  // 1. The whole face is a lens: it magnifies, bulges, turns and can ripple.
  vec2 u = abs(p) / h;
  float r = min(pow(pow(u.x, 3.0) + pow(u.y, 3.0), 1.0 / 3.0), 1.0);
  float k = uWarp.x * (1.0 - uWarp.y * (1.0 - pow(max(r, 1e-4), uWarp.z)));
  float turn = uWarp.w * (1.0 - r * r);
  vec2 at = p * k;
  at = vec2(at.x * cos(turn) - at.y * sin(turn), at.x * sin(turn) + at.y * cos(turn));
  if (uWave.x > 0.0) {
    // Folding a wave into itself a few times gives the slow, uneven swell of a liquid.
    vec2 w = p * uWave.y;
    vec2 q = w;
    for (int j = 1; j < 4; j++) {
      float m = float(j);
      q.x += sin(q.y * (0.7 + 0.45 * m) + uWave.z * 0.8 + m * 1.7) / m;
      q.y += cos(q.x * (0.6 + 0.5 * m) + uWave.z * 0.65 + m * 2.3) / m;
    }
    at += (q - w) * 0.55 * uWave.x;
  }

  // 2. The rounded rim bends light much harder: it shows a squeezed strip of what lies further inside.
  float t = clamp(1.0 - depth / max(uEdge.x, 0.001), 0.0, 1.0);
  float bent = bending(depth);
  at -= n * bent * uEdge.y;
  vec2 near = p - uTouch.xy;
  at -= near * uTouch.w * exp(-dot(near, near) / (uTouch.z * uTouch.z));

  // 3. Soft behind the text, clearer on the rim. Where the rim squeezes a lot into one px it
  // needs a matching blur, or it would flicker. The picture is blurred a little already, and
  // eight pairs of samples on a disc do the rest. They also take the colours apart.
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
    vec2 one = q + o;
    vec2 two = q - o;
    if (uPrism.w > 0.5) {
      one = within(one);
      two = within(two);
    }
    sum += (behind(one) + behind(two)) * w;
    all += w * 2.0;
  }
  vec3 col = sum / all;

  if (uEdge.w > 0.0) {
    col = mix(col, around(p + n * (inside * 2.2 + 3.0)), uEdge.w * t * t * t);
  }

  // Glass takes light away by its thickness, and towards the edge it gets thinner.
  col = mix(vec3(0.5), col, uBody.x);
  float thick = mix(1.0, 1.0 - bent, uPrism.y);
  col = mix(col, vec3(step(0.0, uBody.y)), 1.0 - pow(max(1.0 - abs(uBody.y), 1e-4), thick));

  // 4. The side facing the light is bright, and the far side catches what went through.
  float facing = dot(n, uLight.xy);
  float lit = pow(max(facing, 0.0), uLight.z) + uLight.w * pow(max(-facing, 0.0), uLight.z);
  float line = smoothstep(0.0, px, inside) *
               (1.0 - smoothstep(uRim.y * 0.5, uRim.y * 0.5 + max(uRim.y * 0.6, px), inside));
  float bevel = t * t * t;
  float dark = uRim.w * (1.0 - min(lit, 1.0));
  col *= 1.0 - dark * (line * 0.9 + bevel * 0.45);
  float bright = uRim.x * line * (0.12 + lit) + uRim.z * bevel * lit * 0.6;

  // 5. Touch: the glass lights up from the inside, under the finger.
  vec2 g = (p - uGlow.xy) / max(uGlow.z, 1.0);
  bright += uGlow.w * exp(-dot(g, g) * 2.2) * (0.5 + 0.5 * t);
  col = 1.0 - (1.0 - clamp(col, 0.0, 1.0)) * (1.0 - clamp(bright, 0.0, 1.0));

  col = clamp(col + noise * uBody.z, 0.0, 1.0);
  float alpha = body * uBody.w;
  fragColor = vec4(col * alpha, alpha);
}
