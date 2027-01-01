#version 460 core
// Mercury Horizon: black and silver split by a violet seam that tilts and heaves (14 s).
#include "common.glsl"

void main() {
  vec2 p = place();
  float t = uTime * TAU / 14.0;
  float tilt = radians(12.0) * sin(t) + uPointer.x * 0.08;
  vec2 q = turn(-tilt) * (p - vec2(0.0, 0.07 * sin(t * 2.0) + uPointer.y * 0.04));
  float px = 1.0 / unit();
  vec3 black = vec3(0.039, 0.039, 0.047);
  vec3 silver = vec3(0.722, 0.729, 0.757);
  vec3 violet = vec3(0.659, 0.333, 0.969);
  float d = q.y - 0.022 * sin(q.x * 5.0 + t);
  vec3 c = mix(black, silver, fill(-d));
  c = over(c, violet, fill(abs(d) - 2.0 * px));
  // Thin echoes of the seam on both sides.
  for (int i = 1; i <= 4; i++) {
    float off = float(i * i) * 0.021 + 0.02;
    float fade = 1.0 - float(i) * 0.18;
    c = over(c, silver, fill(abs(d + off) - (2.6 - float(i) * 0.45) * px) * fade);
    c = over(c, black, fill(abs(d - off) - (2.6 - float(i) * 0.45) * px) * fade);
  }
  vec2 s = q - vec2(0.36 * sin(t * 0.5), -0.23);
  c = over(c, silver, fill(disc(s, 0.085)));
  c = over(c, black, fill(disc(q - vec2(-0.36 * sin(t * 0.5), 0.23), 0.085)));
  fragColor = vec4(dither(c), 1.0);
}
