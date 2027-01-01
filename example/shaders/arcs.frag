#version 460 core
// Chromatic Arcs: four thin crossing curves whose phases turn against each other (20 s).
#include "common.glsl"

void main() {
  vec2 p = place() + uPointer * 0.03;
  float t = uTime * TAU / 20.0;
  float px = 1.0 / unit();
  vec3 c = vec3(0.035, 0.043, 0.063);
  vec3 rose = vec3(0.957, 0.247, 0.369);
  vec3 cyan = vec3(0.024, 0.714, 0.831);
  vec3 amber = vec3(0.961, 0.620, 0.043);
  for (int i = 0; i < 4; i++) {
    float k = float(i);
    float way = mod(k, 2.0) < 1.0 ? 1.0 : -1.0;
    vec2 q = turn(k * 0.785 + 0.25 * sin(t * way + k)) * p;
    float a = q.x * (2.3 + 0.25 * k) + t * way + k * 1.6;
    float y = 0.21 * sin(a) + 0.05 * (k - 1.5);
    float s = 0.21 * (2.3 + 0.25 * k) * cos(a);
    float d = abs(q.y - y) / sqrt(1.0 + s * s);
    vec3 ink = i == 0 ? rose : i == 1 ? cyan : i == 2 ? amber : vec3(0.580, 0.640, 0.980);
    c = over(c, ink, fill(d - 3.0 * px));
    c = over(c, ink, fill(abs(d - 16.0 * px) - 0.7 * px) * 0.55);
  }
  for (int i = 0; i < 3; i++) {
    float k = float(i);
    vec2 s = p - vec2(0.42 * sin(t * (k - 1.0) + k * 2.1), 0.26 * cos(t + k * 2.1));
    c = over(c, i == 0 ? rose : i == 1 ? cyan : amber, fill(ring(s, 0.055 + 0.02 * k, 2.5 * px)));
  }
  fragColor = vec4(dither(c), 1.0);
}
