#version 460 core

// Lamp light on one piece of glass. The outline is the one of `..._lens.glsl`. Drawn on the
// canvas of the glass, so glass turned in space turns it with itself.

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec4 uAt;  // middle of the glass, round corner deep inside, 0
uniform vec4 uBox; // half width, half height, corner size, corner exponent

out vec4 fragColor;

#include "liquid_glass_design_common.glsl"
#include "liquid_glass_design_glow.glsl"

void main() {
  vec2 f = FlutterFragCoord().xy;
  vec2 p = f - uAt.xy;
  vec2 h = uBox.xy;
  vec3 a = outline(p, h, uBox.z, uBox.w);
  float inside = -a.x;
  float body = clamp(0.5 + inside / uEdge.y, 0.0, 1.0);
  if (body <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }
  vec3 b = outline(p, h, uAt.z, 2.0);
  float deep = smoothstep(0.0, 1.0, inside / max(uBox.z, 1.0));
  vec2 n = normalize(mix(a.yz, b.yz, deep) + vec2(1e-5, 0.0));
  fragColor = lamplight(p, n, mix(inside, -b.x, deep), f) * body;
}
