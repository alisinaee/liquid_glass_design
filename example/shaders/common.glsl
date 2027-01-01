// What every background of the catalog shares: the inputs and a few crisp shapes.
#include <flutter/runtime_effect.glsl>
precision highp float;

uniform vec2 uSize;     // of the painted area, logical pixels
uniform float uTime;    // seconds
uniform vec2 uPointer;  // -1..1 from the middle, eased; 0 without a pointer
uniform float uPixel;   // logical pixels per device pixel
uniform float uLight;   // 1 in the light appearance

out vec4 fragColor;

const float TAU = 6.28318530718;

// The size things are drawn at: the same on a tile and on a stage, within limits.
float unit() { return clamp(min(uSize.x, uSize.y), 280.0, 760.0); }

// Position around the middle, in units.
vec2 place() { return (FlutterFragCoord().xy - uSize * 0.5) / unit(); }

// 1 inside a shape with the signed distance d (in units), with a crisp smoothed edge.
float fill(float d) { return clamp(0.5 - d * unit() / max(uPixel, 0.25), 0.0, 1.0); }

float disc(vec2 p, float r) { return length(p) - r; }
float ring(vec2 p, float r, float w) { return abs(length(p) - r) - w; }
float box(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
mat2 turn(float a) { return mat2(cos(a), sin(a), -sin(a), cos(a)); }
vec3 over(vec3 under, vec3 top, float a) { return mix(under, top, a); }
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
// Keeps slow gradients from banding.
vec3 dither(vec3 c) { return c + (hash(FlutterFragCoord().xy) - 0.5) / 255.0; }
