#version 460 core
// Solaris Orbits: three hard discs on ellipses around one middle (22 s).
#include "common.glsl"

void main() {
  vec2 p = place();
  float t = uTime * TAU / 22.0;
  float wide = clamp(uSize.x / unit(), 1.0, 2.2);
  vec2 m = uPointer * 0.035;
  vec3 c = vec3(0.071, 0.051, 0.039);
  vec2 mid = vec2(0.02 * wide, 0.02);
  vec3 orange = vec3(1.000, 0.353, 0.122);
  vec3 amber = vec3(1.000, 0.690, 0.125);
  vec3 cream = vec3(1.000, 0.953, 0.839);

  // The paths themselves, as hairlines.
  for (int i = 1; i <= 3; i++) {
    float r = 0.17 * float(i) + 0.03;
    float d = (length((p - mid) * vec2(1.0 / wide, 1.0)) - r);
    c = over(c, cream, fill(abs(d) - 0.0012) * 0.22);
  }
  vec2 a = p - mid - vec2(0.20 * wide * cos(t), 0.20 * sin(t)) - m;
  c = over(c, mix(orange, vec3(0.80, 0.20, 0.06), clamp(a.y * 2.0 + 0.5, 0.0, 1.0)), fill(disc(a, 0.23)));
  vec2 b = p - mid - vec2(0.37 * wide * cos(t * 1.0 + 2.5), 0.37 * sin(t * 1.0 + 2.5)) + m;
  c = over(c, amber, fill(disc(b, 0.15)));
  vec2 d = p - mid - vec2(0.54 * wide * cos(-t + 4.4), 0.54 * sin(-t + 4.4)) - m * 2.0;
  c = over(c, cream, fill(disc(d, 0.075)));
  c = over(c, orange, fill(ring(b, 0.205, 0.006)));
  fragColor = vec4(dither(c), 1.0);
}
