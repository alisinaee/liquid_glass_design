#version 460 core

// What the glass throws on things behind it: one wide and soft shadow, and a tight one where
// it touches them. Nothing is drawn under the glass itself.

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uCenter; // middle of the glass
uniform vec4 uBox;    // half width, half height, corner size, corner exponent
uniform vec4 uShadow; // drop, softness, strength, contact strength
uniform float uSlide; // how far the wide shadow has moved sideways, for glass that is turned

out vec4 fragColor;

float away(vec2 d) {
  float r = uBox.z;
  float n = uBox.w;
  vec2 q = abs(d) - uBox.xy + r;
  if (q.x <= 0.0 || q.y <= 0.0) return max(q.x, q.y) - r;
  float l = pow(pow(q.x, n) + pow(q.y, n), 1.0 / n);
  return (l - r) / max(length(pow(q / l, vec2(n - 1.0))), 1e-5);
}

void main() {
  vec2 f = FlutterFragCoord().xy;
  vec2 p = f - uCenter;
  float d = away(p);
  if (d < -2.0) {
    fragColor = vec4(0.0);
    return;
  }
  float wide = 1.0 - smoothstep(-uShadow.y, uShadow.y, away(p - vec2(uSlide, uShadow.x)));
  float tight = exp(-max(d, 0.0) / 2.5);
  float noise = fract(52.9829189 * fract(dot(f, vec2(0.06711056, 0.00583715)))) - 0.5;
  fragColor = vec4(0.0, 0.0, 0.0, clamp(wide * wide * uShadow.z + tight * uShadow.w + noise / 255.0, 0.0, 1.0));
}
