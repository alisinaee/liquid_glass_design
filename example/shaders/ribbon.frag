#version 460 core
// Obsidian Ribbon: sharp curved bands on near black, drifting in a figure of eight (18 s).
#include "common.glsl"

// The distance to a curve y(x), made true across its slope.
float across(vec2 p, float k, float phase, float lift) {
  float a = p.x * k + phase;
  float y = 0.20 * sin(a) + 0.07 * sin(a * 2.1 + phase * 0.5) + lift;
  float s = 0.20 * k * cos(a) + 0.147 * k * cos(a * 2.1 + phase * 0.5);
  return (p.y - y) / sqrt(1.0 + s * s);
}

void main() {
  vec2 p = place();
  float t = uTime * TAU / 18.0;
  // A figure of eight of about 14 px a second.
  p += vec2(40.0 * sin(t), 20.0 * sin(2.0 * t)) / unit() + uPointer * 0.03;
  float px = 1.0 / unit();
  vec3 c = vec3(0.043, 0.051, 0.071);
  c += vec3(0.020, 0.030, 0.065) * smoothstep(0.9, 0.0, length(p - vec2(0.2, -0.2)));
  vec3 blue = vec3(0.145, 0.388, 0.922);
  vec3 sky = vec3(0.220, 0.741, 0.973);

  vec2 q = turn(-0.34) * p;
  for (int i = 0; i < 3; i++) {
    float k = float(i) - 1.0;
    float phase = 1.7 * k + 0.35 * sin(t + k);
    float d = across(q, 2.5 + 0.4 * k, phase, k * 0.36);
    // 32 px of blue, and 10 px of sky beside it.
    c = over(c, mix(blue, vec3(0.09, 0.20, 0.55), clamp(d / (32.0 * px) + 0.5, 0.0, 1.0)), fill(abs(d) - 20.0 * px));
    c = over(c, sky, fill(abs(d + 38.0 * px) - 5.0 * px));
    c = over(c, vec3(0.22, 0.741, 0.973), fill(abs(d - 31.0 * px) - 0.8 * px) * 0.75);
  }
  fragColor = vec4(dither(c), 1.0);
}
