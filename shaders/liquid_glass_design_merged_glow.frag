#version 460 core

// Lamp light on merged glass: one lit rim along the joined outline. The outline is worked out
// as in `..._merged.frag`.

#include <flutter/runtime_effect.glsl>

precision highp float;

#include "liquid_glass_design_common.glsl"
#include "liquid_glass_design_glow.glsl"
#include "liquid_glass_design_field.glsl"

out vec4 fragColor;

void main() {
  vec2 p = FlutterFragCoord().xy;
  float px = uEdge.y;
  vec4 outer = joined(p, false);
  float d = outer.x;
  float seen = outer.y;
  vec2 slope = outer.zw;
  float inside = -d / clamp(length(slope), 0.3, 1.0);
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
  // The direction of the edge, from the shapes, turning smoothly deep inside.
  float soft = max(uMerge.y, max(uEdge.x * 1.5, 24.0));
  float deepD = 1e5;
  vec2 inner = vec2(0.0);
  float corner = 1.0;
  for (int i = 0; i < GLASS_SHAPES; i++) {
    if (float(i) >= uMerge.x) {
      break;
    }
    vec4 s = uShape[i];
    vec2 q = p - s.xy;
    vec2 away = abs(q) - s.zw;
    if (max(away.x, away.y) > min(deepD, 1e4) + soft) {
      continue;
    }
    vec4 form = uForm[i];
    vec3 b = outline(q, s.zw, clamp(uMerge.z, form.x, min(s.z, s.w)), 2.0);
    float m = clamp(0.5 + 0.5 * (deepD - b.x) / soft, 0.0, 1.0);
    deepD = mix(deepD, b.x, m) - soft * 0.5 * m * (1.0 - m);
    inner = mix(inner, b.yz, m);
    corner = mix(corner, form.x, m);
  }
  float deep = smoothstep(0.0, 1.0, inside / max(corner, 1.0));
  vec2 n = mix(slope, inner, deep);
  n /= max(length(n), 0.35);
  float depth = mix(edge, max(-deepD, 0.0), deep);
  fragColor = lamplight(p, n, depth, p) * body * seen;
}
