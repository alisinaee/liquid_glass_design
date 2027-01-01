#version 460 core
// Kinetic Grid: a 48 px mesh with green vertices that pans at 30 degrees, 16 px a second.
#include "common.glsl"

const float CELL = 48.0;

void main() {
  vec2 at = FlutterFragCoord().xy - uSize * 0.5;
  vec2 move = vec2(0.866, 0.5) * uTime * 16.0 + uPointer * 16.0;
  vec2 q = mod(at + move, CELL) - CELL * 0.5;
  vec2 id = floor((at + move) / CELL);
  vec3 c = mix(vec3(0.051, 0.063, 0.078), vec3(0.937, 0.937, 0.957), uLight);
  vec3 line = mix(vec3(0.200, 0.235, 0.300), vec3(0.760, 0.760, 0.790), uLight);
  float px = max(uPixel, 0.25);
  vec2 from = CELL * 0.5 - abs(q);
  c = over(c, line, clamp((0.75 - min(from.x, from.y)) / px + 0.5, 0.0, 1.0));
  // Big soft fields of colour move under the mesh, so that the glass has something to bend.
  vec2 p = place();
  vec3 green = vec3(0.063, 0.725, 0.506);
  vec2 a = p - vec2(0.42 * sin(uTime * 0.17), 0.24 * cos(uTime * 0.23));
  c = over(c, green, fill(ring(a, 0.24, 0.020)) * 0.85);
  vec2 b = p - vec2(-0.40 * cos(uTime * 0.13), 0.18 * sin(uTime * 0.19));
  c = over(c, vec3(0.231, 0.510, 0.965), fill(disc(b, 0.13)) * 0.9);
  float dot_ = length(CELL * 0.5 - abs(q)) - 3.0;
  c = over(c, green, clamp(0.5 - dot_ / px, 0.0, 1.0) * (hash(id) > 0.3 ? 1.0 : 0.45));
  fragColor = vec4(dither(c), 1.0);
}
