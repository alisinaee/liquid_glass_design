#version 460 core
// Aurora Mesh: saturated colours that flow into each other, cut by crisp rings, bars and
// dots, so that glass has both colour and edges to bend (24 s).
#include "common.glsl"

// A soft spot of colour.
float spot(vec2 p, vec2 at, float r) {
  vec2 d = p - at;
  return exp(-dot(d, d) / (r * r));
}

void main() {
  vec2 p = place() + uPointer * 0.025;
  float t = uTime * TAU / 24.0;
  vec2 w = p + 0.07 * vec2(sin(p.y * 4.0 + t), cos(p.x * 3.4 - t));
  vec3 c = vec3(0.145, 0.090, 0.420);
  c = mix(c, vec3(0.925, 0.130, 0.470), spot(w, vec2(-0.55 + 0.10 * sin(t), -0.22), 0.52));
  c = mix(c, vec3(1.000, 0.520, 0.100), spot(w, vec2(0.18, -0.50 + 0.08 * cos(t)), 0.44));
  c = mix(c, vec3(0.020, 0.700, 0.820), spot(w, vec2(0.58, 0.20 + 0.09 * sin(t * 2.0)), 0.50));
  c = mix(c, vec3(0.470, 0.180, 0.960), spot(w, vec2(-0.16 + 0.08 * cos(t), 0.48), 0.46));
  c = mix(c, vec3(0.100, 0.380, 0.980), spot(w, vec2(-0.85, 0.42), 0.40));

  float px = 1.0 / unit();
  vec3 white = vec3(1.0, 0.96, 0.92);
  vec3 ink = vec3(0.055, 0.035, 0.160);
  vec3 sun = vec3(1.000, 0.780, 0.240);

  // Slanted stripes, thin and even.
  vec2 s = turn(0.62) * p;
  float stripe = abs(fract(s.x * 9.0 - t / TAU) - 0.5) / 9.0;
  float where = smoothstep(0.62, 0.20, length(p - vec2(-0.48, 0.30)));
  c = over(c, white, fill(stripe - 2.6 * px) * where * 0.75);

  // A big ring and a small one.
  c = over(c, white, fill(ring(p - vec2(-0.30 + 0.04 * sin(t), -0.10), 0.225, 5.0 * px)) * 0.92);
  c = over(c, ink, fill(ring(p - vec2(-0.30 + 0.04 * sin(t), -0.10), 0.165, 11.0 * px)));
  c = over(c, white, fill(ring(p - vec2(0.44, -0.24 + 0.04 * cos(t)), 0.095, 3.0 * px)));

  // Discs, each crisp.
  c = over(c, sun, fill(disc(p - vec2(0.30, 0.15 + 0.05 * sin(t)), 0.125)));
  c = over(c, ink, fill(disc(p - vec2(-0.06 + 0.06 * cos(t), 0.27), 0.072)));
  c = over(c, white, fill(disc(p - vec2(0.08, -0.25 - 0.04 * sin(t)), 0.040)));

  // Bars like a level meter.
  for (int i = 0; i < 6; i++) {
    float k = float(i);
    float h = 0.06 + 0.07 * (0.5 + 0.5 * sin(t * 2.0 + k * 1.7));
    vec2 q = p - vec2(0.50 + 0.048 * k, 0.34 - h);
    c = over(c, mod(k, 2.0) < 1.0 ? white : ink, fill(box(q, vec2(0.014, h), 0.012)));
  }

  // A fine grid of dots in the far corner.
  vec2 g = fract(p * 17.0) - 0.5;
  float dots = fill((length(g) - 0.11) / 17.0);
  c = over(c, white, dots * smoothstep(0.55, 0.15, length(p - vec2(0.62, -0.38))) * 0.8);

  // A wave that crosses everything.
  float y = 0.07 * sin(p.x * 5.2 + t) + 0.05;
  c = over(c, white, fill(abs(p.y - y - 0.40) - 2.2 * px) * 0.9);
  c = over(c, ink, fill(abs(p.y - y + 0.40) - 7.0 * px));
  fragColor = vec4(dither(c), 1.0);
}
