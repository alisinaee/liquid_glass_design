#version 460 core
// Bold Type: big letters and blocks in strong contrast on a fine grid. Glass shows on it how
// it bends, magnifies and splits (20 s).
#include "common.glsl"

// Distance to a stroke from a to b, w thick.
float line(vec2 p, vec2 a, vec2 b, float w) {
  vec2 d = b - a;
  vec2 q = p - a;
  return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)) - w;
}

// Four letters in a cell of 1 by 1.4 around the middle.
float letter(vec2 p, int which) {
  float w = 0.13;
  if (which == 0) { // A
    return min(min(line(p, vec2(-0.38, 0.60), vec2(0.0, -0.60), w),
                   line(p, vec2(0.38, 0.60), vec2(0.0, -0.60), w)),
               line(p, vec2(-0.22, 0.18), vec2(0.22, 0.18), w * 0.8));
  }
  if (which == 1) { // g, as a bowl and a hook
    float bowl = abs(length(p - vec2(-0.02, -0.18)) - 0.34) - w;
    float stem = line(p, vec2(0.34, -0.55), vec2(0.34, 0.46), w);
    vec2 q = p - vec2(0.02, 0.44);
    float hook = max(abs(length(q) - 0.32) - w, -q.y);
    return min(min(bowl, stem), hook);
  }
  if (which == 2) { // R
    vec2 q = p - vec2(0.0, -0.28);
    float bowl = max(abs(length(q) - 0.30) - w, -q.x);
    float back = min(line(p, vec2(-0.30, -0.58), vec2(-0.30, 0.60), w),
                     min(line(p, vec2(-0.30, -0.58), vec2(0.0, -0.58), w),
                         line(p, vec2(-0.30, 0.02), vec2(0.0, 0.02), w)));
    return min(min(bowl, back), line(p, vec2(0.0, 0.05), vec2(0.34, 0.60), w));
  }
  // &, as two rings and a tail
  float top = abs(length(p - vec2(-0.04, -0.34)) - 0.21) - w * 0.85;
  float low = abs(length(p - vec2(-0.08, 0.28)) - 0.31) - w * 0.85;
  return min(min(top, low), line(p, vec2(-0.10, -0.08), vec2(0.40, 0.60), w * 0.85));
}

void main() {
  vec2 p = place() + uPointer * 0.02;
  float t = uTime * TAU / 20.0;
  float px = 1.0 / unit();
  vec3 ink = vec3(0.063, 0.055, 0.094);
  vec3 paper = vec3(0.957, 0.925, 0.855);
  vec3 red = vec3(0.965, 0.255, 0.180);
  vec3 blue = vec3(0.110, 0.345, 0.930);
  vec3 yellow = vec3(0.995, 0.770, 0.130);

  vec3 c = ink;
  vec2 grid = abs(fract(p * 12.0) - 0.5) / 12.0;
  float rule = 0.5 / 12.0 - max(grid.x, grid.y);
  c = over(c, paper, fill(rule - 0.6 * px) * 0.22);

  // Blocks of colour behind the letters.
  c = over(c, blue, fill(box(p - vec2(-0.52, -0.22), vec2(0.30, 0.30), 0.02)));
  c = over(c, red, fill(disc(p - vec2(0.48, 0.18 + 0.03 * sin(t)), 0.27)));
  c = over(c, yellow, fill(box(turn(0.5 + 0.1 * sin(t)) * (p - vec2(0.02, 0.34)), vec2(0.17), 0.01)));

  // The letters, which drift a little.
  float drift = 0.025 * sin(t);
  float size = 0.38;
  c = over(c, paper, fill(letter((p - vec2(-0.43 + drift, -0.04)) / size, 0) * size));
  c = over(c, yellow, fill(letter((p - vec2(0.00, -0.10 - drift)) / size, 1) * size));
  c = over(c, paper, fill(letter((p - vec2(0.43 - drift, 0.03)) / size, 2) * size));
  c = over(c, blue, fill(letter((p - vec2(0.84, -0.22)) / 0.24, 3) * 0.24));
  c = over(c, red, fill(letter((p - vec2(-0.86, 0.22)) / 0.26, 3) * 0.26));

  // Rows of bars, like lines of small print.
  for (int i = 0; i < 3; i++) {
    float k = float(i);
    float y = 0.33 + 0.052 * k;
    float cell = floor((p.x + k * 0.037 + 0.012 * t) * 14.0);
    float len = 0.018 + 0.014 * hash(vec2(cell, k));
    vec2 q = vec2(fract((p.x + k * 0.037 + 0.012 * t) * 14.0) / 14.0 - 0.5 / 14.0, p.y - y);
    float where = step(-0.75, p.x) * step(p.x, -0.15);
    c = over(c, paper, fill(box(q, vec2(len, 0.011), 0.008)) * where);
    c = over(c, paper, fill(box(q - vec2(0.0, -0.75), vec2(len, 0.011), 0.008)) * step(0.12, p.x) * step(p.x, 0.72));
  }

  // Stripes in the top corner.
  float s = abs(fract((p.x + p.y) * 13.0) - 0.5) / 13.0;
  c = over(c, yellow, fill(s - 0.016) * step(0.62, p.x - p.y) * step(p.y, -0.2));
  fragColor = vec4(dither(c), 1.0);
}
