#version 460 core

// The shadow of merged glass: wide and soft, and tight where it touches. Nothing under the glass.

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec4 uShadow; // drop, softness, strength, contact strength
#include "liquid_glass_design_field.glsl"

out vec4 fragColor;

// Distance to the union of the shapes, and how visible it is there.
vec2 away(vec2 p) {
  float d = 1e5;
  vec2 face = vec2(0.0, 1.0);
  float seen = 0.0;
  for (int i = 0; i < GLASS_SHAPES; i++) {
    if (float(i) >= uMerge.x) {
      break;
    }
    vec4 s = uShape[i];
    vec2 q = p - s.xy;
    vec2 off = abs(q) - s.zw;
    if (max(off.x, off.y) > min(d, 1e4) + uMerge.y) {
      continue;
    }
    // Circles are near enough for something this soft.
    float r = min(uForm[i].x * 0.72, min(s.z, s.w));
    vec2 c = off + r;
    float a = min(max(c.x, c.y), 0.0) + length(max(c, 0.0)) - r;
    vec2 way = facing(q, s.zw);
    float k = reaching(face, way);
    float h = clamp(0.5 + 0.5 * (d - a) / k, 0.0, 1.0);
    d = mix(d, a, h) - k * h * (1.0 - h);
    face = mix(face, way, h);
    seen = mix(seen, uForm[i].z, h);
  }
  return vec2(d, seen);
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  vec2 d = away(p);
  if (d.x < -2.0) {
    fragColor = vec4(0.0);
    return;
  }
  vec2 dropped = away(p - vec2(0.0, uShadow.x));
  float wide = 1.0 - smoothstep(-uShadow.y, uShadow.y, dropped.x);
  float tight = exp(-max(d.x, 0.0) / 2.5);
  float noise = fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))) - 0.5;
  float a = wide * wide * uShadow.z * dropped.y + tight * uShadow.w * d.y;
  fragColor = vec4(0.0, 0.0, 0.0, clamp(a + noise / 255.0, 0.0, 1.0));
}
