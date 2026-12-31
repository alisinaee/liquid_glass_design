#version 460 core

#include <flutter/runtime_effect.glsl>

// ImageFilter.shader binds uSize (float 0..1) and uTexture (sampler 0).
uniform vec2 uSize;
uniform vec2 uCenter;
uniform vec2 uHalfSize;
uniform vec4 uShape;    // cornerRadius, cornerExponent, edgeWidth, edgeBend
uniform vec4 uOptics;   // edgeCurve, reflect, prism, zoom
uniform vec4 uLens;     // bulge, dome, twistRadians, clearWidth
uniform vec4 uRim;      // rimStrength, rimWidth, gloss, innerDark
uniform vec4 uLight;    // lightDirX, lightDirY, lightSpread, lightFar
uniform vec4 uBody;     // contrast, tint, grainOpacity, alpha
uniform vec4 uPointer;  // pointerX, pointerY, glowRadius, glowStrength
uniform vec4 uTouch;    // hoverLens, devicePixelRatio, blurSigma, rimBlurSigma

uniform sampler2D uTexture;

out vec4 fragColor;

// Signed distance to a continuous superellipse box (negative inside) and
// outward unit normal in xy/yz.
vec3 superellipseSdf(vec2 d, vec2 h, float r, float n) {
  vec2 side = vec2(d.x < 0.0 ? -1.0 : 1.0, d.y < 0.0 ? -1.0 : 1.0);
  float clampedR = clamp(r, 0.0, min(h.x, h.y));
  vec2 q = abs(d) - h + clampedR;
  if (q.x <= 0.0 || q.y <= 0.0) {
    if (q.x > q.y) {
      return vec3(q.x - clampedR, side.x, 0.0);
    }
    return vec3(q.y - clampedR, 0.0, side.y);
  }
  vec2 qSafe = max(q, vec2(1e-4));
  float e = max(n, 2.0);
  float l = pow(pow(qSafe.x, e) + pow(qSafe.y, e), 1.0 / e);
  vec2 g = pow(max(qSafe / max(l, 1e-4), vec2(1e-5)), vec2(e - 1.0));
  float k = max(length(g), 1e-5);
  return vec3((l - clampedR) / k, (g / k) * side);
}

// Low-amplitude screen-space hash dither in [-0.5, 0.5] to suppress banding.
float grain(vec2 p) {
  return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))) - 0.5;
}

// Normalized spectral weights across t in [0, 1] (red -> green -> blue).
vec3 spectrum(float t) {
  float r = 1.0 - smoothstep(0.20, 0.62, t) + 0.50 * smoothstep(0.78, 1.00, t);
  float g = smoothstep(0.08, 0.42, t) * (1.0 - smoothstep(0.55, 0.92, t));
  float b = smoothstep(0.46, 0.80, t);
  return vec3(r, g, b);
}

vec3 sampleClamped(vec2 px, vec2 size) {
  vec2 uv = clamp(px / max(size, vec2(1.0)), vec2(0.001), vec2(0.999));
  return texture(uTexture, uv).rgb;
}

// Bounded 5-tap chromatic dispersion along the refraction vector.
vec3 sampleDispersed(vec2 px, vec2 way, vec2 size, float dither) {
  vec3 sum = vec3(0.0);
  vec3 weights = vec3(0.0);
  for (int i = 0; i < 5; i++) {
    float t = (float(i) + 0.5 + dither * 0.35) / 5.0;
    vec3 w = spectrum(clamp(t, 0.0, 1.0));
    sum += sampleClamped(px + way * (t * 2.0 - 1.0), size) * w;
    weights += w;
  }
  return sum / max(weights, vec3(1e-4));
}

void main() {
  vec2 size = max(uSize, vec2(1.0));
  vec2 p = FlutterFragCoord().xy;

  float px = 1.0 / max(uTouch.y, 1.0);
  vec2 h = max(uHalfSize, vec2(1.0));
  vec2 d = p - uCenter;

  float cornerR = uShape.x;
  float cornerN = uShape.y;
  float edgeWidth = max(uShape.z, 0.001);
  float edgeBend = uShape.w;

  // Outer superellipse blended smoothly into circular SDF deep inside
  // so wide bevel rims stay free of corner creases.
  vec3 outer = superellipseSdf(d, h, cornerR, cornerN);
  vec3 inner = superellipseSdf(d, h, cornerR, 2.0);
  float deep = smoothstep(0.0, 1.0, -outer.x / max(cornerR, 1.0));
  float depth = mix(-outer.x, -inner.x, deep);
  vec2 n = normalize(mix(outer.yz, inner.yz, deep) + vec2(1e-5, 0.0));

  float body = clamp(0.5 + (-outer.x) / max(px, 0.001), 0.0, 1.0);
  if (body <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }

  // Whole-face lens magnification, bulge, and optional twist.
  float invZoom = 1.0 / max(uOptics.w, 0.01);
  vec2 u = abs(d) / h;
  float rFace = min(pow(pow(max(u.x, 1e-4), 3.0) + pow(max(u.y, 1e-4), 3.0), 1.0 / 3.0), 1.0);
  float dome = max(uLens.y, 0.25);
  float kLens = invZoom * (1.0 - uLens.x * (1.0 - pow(max(rFace, 1e-4), dome)));
  float twist = uLens.z * (1.0 - rFace * rFace);
  vec2 e = d * kLens;
  if (abs(twist) > 1e-4) {
    float cs = cos(twist);
    float sn = sin(twist);
    e = vec2(e.x * cs - e.y * sn, e.x * sn + e.y * cs);
  }

  // Smooth bevel refraction curve along the edge band.
  float t = clamp(1.0 - depth / edgeWidth, 0.0, 1.0);
  float curve = max(uOptics.x, 0.5);
  float bent = 1.0 - pow(max(1.0 - pow(max(t, 1e-5), curve), 0.0), 1.0 / curve);
  vec2 at = uCenter + e - n * bent * edgeBend;

  // Interactive pointer micro-lens.
  vec2 near = p - uPointer.xy;
  float glowR = max(uPointer.z, 1.0);
  float hoverLens = uTouch.x;
  if (abs(hoverLens) > 1e-4) {
    at -= near * hoverLens * 0.01 * exp(-dot(near, near) / (glowR * glowR));
  }

  // Optional bounded chromatic dispersion along displacement vector.
  float gNoise = grain(p);
  vec2 way = (at - p) * uOptics.z * 0.16;
  vec3 col;
  if (uOptics.z > 0.001 && dot(way, way) > 0.04) {
    col = sampleDispersed(at, way, size, gNoise);
  } else {
    col = sampleClamped(at, size);
  }

  // Subtle internal edge reflection.
  float refl = uOptics.y;
  if (refl > 0.001) {
    vec3 mirror = sampleClamped(p + n * (depth * 2.2 + 3.0), size);
    col = mix(col, mirror, refl * t * t * t);
  }

  // Contrast and thickness-weighted tinting (thinner near the curved edge).
  col = mix(vec3(0.5), col, uBody.x);
  float tint = clamp(uBody.y, -1.0, 1.0);
  float thick = mix(1.0, 1.0 - bent, clamp(uOptics.z, 0.0, 1.0) * 0.5);
  float tintMix = 1.0 - pow(max(1.0 - abs(tint), 1e-4), thick);
  col = mix(col, vec3(step(0.0, tint)), tintMix);

  // Directional + far-side specular rim lighting and dark inner bevel.
  vec2 lightDir = normalize(uLight.xy + vec2(1e-5, 0.0));
  float spread = max(uLight.z, 0.05);
  float facing = dot(n, lightDir);
  float lit = pow(max(facing, 0.0), spread) + uLight.w * pow(max(-facing, 0.0), spread);

  float rimW = max(uRim.y, 0.5);
  float edgeDepth = max(-outer.x, 0.0);
  float line = smoothstep(0.0, max(px, 0.5), edgeDepth) *
               (1.0 - smoothstep(rimW * 0.5, rimW * 0.5 + max(rimW * 0.6, px), edgeDepth));
  float bevel = t * t * t;
  float dark = uRim.w * (1.0 - min(lit, 1.0));
  col *= 1.0 - clamp(dark * (line * 0.90 + bevel * 0.45), 0.0, 0.95);

  float bright = uRim.x * line * (0.12 + lit) + uRim.z * bevel * lit * 0.60;

  // Pointer sheen glow from inside the surface.
  if (uPointer.w > 0.001) {
    vec2 gt = (p - uPointer.xy) / glowR;
    bright += uPointer.w * exp(-dot(gt, gt) * 2.2) * (0.5 + 0.5 * t);
  }

  // Screen-blend highlight and apply subtle dither grain.
  col = 1.0 - (1.0 - clamp(col, 0.0, 1.0)) * (1.0 - clamp(bright, 0.0, 1.0));
  col = clamp(col + gNoise * uBody.z, 0.0, 1.0);

  float a = body * clamp(uBody.w, 0.0, 1.0);
  fragColor = vec4(col * a, a);
}
