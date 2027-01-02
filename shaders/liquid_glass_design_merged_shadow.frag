#version 460 core

// The shadow of merged glass: wide and soft, and tight where it touches. Nothing under the glass.

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec4 uShadow; // drop, softness, strength, contact strength
#include "liquid_glass_design_common.glsl"
#include "liquid_glass_design_field.glsl"

out vec4 fragColor;

void main() {
  vec2 p = FlutterFragCoord().xy;
  // The same outline as the glass has, so that the shadow starts where the glass ends.
  vec4 d = joined(p, false);
  if (d.x < -2.0) {
    fragColor = vec4(0.0);
    return;
  }
  vec4 dropped = joined(p - vec2(0.0, uShadow.x), true);
  float wide = 1.0 - smoothstep(-uShadow.y, uShadow.y, dropped.x);
  // Where the slope is flat, between two sides, d says less than the real distance.
  float tight = exp(-max(d.x, 0.0) / (2.5 * clamp(length(d.zw), 0.3, 1.0)));
  float noise = fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))) - 0.5;
  float a = wide * wide * uShadow.z * dropped.y + tight * uShadow.w * d.y;
  fragColor = vec4(0.0, 0.0, 0.0, clamp(a + noise / 255.0, 0.0, 1.0));
}
