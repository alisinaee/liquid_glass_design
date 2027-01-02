#version 460 core
// The set of Studio: a black studio and a white cyclorama, softboxes, neon tubes, a mirror
// floor with the rings of a drop, and monochrome art. Lengths are in design units around the
// middle of the set.
#include <flutter/runtime_effect.glsl>
precision highp float;

uniform vec2 uSize;    // logical pixels
uniform vec2 uMiddle;  // of the set, logical pixels
uniform vec4 uCamera;  // pan x, pan y, zoom, logical px per design unit
uniform vec4 uTone;    // day, how wide the screen is, floor, strips
uniform vec4 uSoft;    // x and warmth of the softbox, art, its blur
uniform vec4 uRipple;  // age, strength, 0, 0
uniform vec4 uNeon;    // cyan, magenta, amber, 0
uniform vec4 uLampA;   // x, y, strength, 0 of the key, fill and rim lamp
uniform vec4 uLampB;
uniform vec4 uLampC;
uniform vec2 uLean;    // -1..1, for the parallax
uniform vec4 uKey;     // colour of the key light, and how bright the set is
uniform vec4 uShape0;  // middle and half size of every piece, for its shadows
uniform vec4 uShape1;
uniform vec4 uShape2;
uniform vec4 uShape3;
uniform vec4 uShape4;
uniform vec4 uShape5;

out vec4 fragColor;

const float FLOOR = 190.0;

float box(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
float seg(vec2 p, vec2 a, vec2 b) {
  vec2 pa = p - a, ba = b - a;
  return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

// A tube of neon: a hot core, a halo and a wide spill on the wall.
vec3 tube(float d, vec3 hue, float power) {
  float core = 1.0 - smoothstep(2.0, 4.0, d);
  float halo = exp(-d / 13.0);
  float spill = exp(-d / 85.0);
  return power * (hue * (halo * 0.62 + spill * 0.20) + mix(hue, vec3(1.0), 0.75) * core);
}

// All that shines by itself.
vec3 shine(vec2 p) {
  float wide = uTone.y;
  vec3 c = vec3(0.0);
  // The strip softbox, soft at its edges and brightest in its middle.
  if (uSoft.y > 0.0) {
    vec2 q = p - vec2(uSoft.x * mix(1.0, 1.7, wide), -40.0);
    float d = box(q, vec2(15.0, 235.0), 15.0);
    float face = (1.0 - smoothstep(-9.0, 7.0, d)) * (1.0 - 0.55 * smoothstep(0.1, 1.0, abs(q.y) / 235.0));
    c += uSoft.y * uKey.rgb * (face * 0.86 + exp(-max(d, 0.0) / 34.0) * 0.14);
  }
  // Strip lights high up, for the floor to show.
  if (uTone.w > 0.0) {
    float sx = mix(1.0, 2.0, wide);
    float a = box(p - vec2(-116.0 * sx, -150.0), vec2(3.0, 190.0), 3.0);
    float b = box(p - vec2(134.0 * sx, -110.0), vec2(1.5, 150.0), 1.5);
    float d = min(a, b);
    c += uTone.w * vec3(0.93, 0.95, 1.0) * ((1.0 - smoothstep(-2.0, 2.0, d)) * 0.7 + exp(-max(d, 0.0) / 16.0) * 0.13);
  }
  if (uNeon.x + uNeon.y + uNeon.z > 0.0) {
    float sx = mix(1.0, 1.75, wide);
    // A magenta ring, open at its foot.
    vec2 q = p - vec2(-44.0 * sx, -66.0);
    float ring = abs(length(q) - 158.0);
    if (q.y > 104.0) ring = length(vec2(abs(q.x) - 119.0, q.y - 104.0));
    c += tube(ring, vec3(1.0, 0.10, 0.62), uNeon.y);
    c += tube(seg(p, vec2(118.0 * sx, -252.0), vec2(118.0 * sx, 112.0)), vec3(0.05, 0.86, 1.0), uNeon.x);
    c += tube(seg(p, vec2(-150.0 * sx, 172.0), vec2(72.0 * sx, 172.0)), vec3(1.0, 0.66, 0.16), uNeon.z);
  }
  return c;
}

// How much of the light of [lamp] a piece keeps from this place of the wall.
float cover(vec2 p, vec4 shape) {
  float r = min(shape.z, shape.w) * 0.7;
  return shape.z < 40.0 ? 0.0 : 1.0 - smoothstep(-22.0, 30.0, box(p - shape.xy, shape.zw, r));
}
float shadowOf(vec2 p, vec4 lamp) {
  vec2 q = p + normalize(lamp.xy + vec2(0.001)) * 46.0;
  return lamp.z * max(max(max(cover(q, uShape0), cover(q, uShape1)), max(cover(q, uShape2), cover(q, uShape3))),
      max(cover(q, uShape4), cover(q, uShape5)));
}

// On the white wall a lamp tints what is near it, and every piece throws a shadow away from
// it, in the colour of what light is left.
vec3 inRoom(vec2 p, vec3 c, vec4 lamp, vec3 hue) {
  vec2 q = p - lamp.xy * 0.9;
  float near = exp(-dot(q, q) / 24000.0) * min(lamp.z, 1.3);
  c = mix(c, c * hue, near * 0.75);
  // Only beside a piece: behind its glass the wall stays clean.
  float under = max(max(max(cover(p, uShape0), cover(p, uShape1)), max(cover(p, uShape2), cover(p, uShape3))),
      max(cover(p, uShape4), cover(p, uShape5)));
  float shade = shadowOf(p, lamp) * (1.0 - under);
  return c * (1.0 - shade * 0.20 * mix(vec3(1.0), hue, 0.9));
}

// Arches, a sphere and a screen of dots: how light (x) and how much of it there is (y).
vec2 art(vec2 p) {
  float wide = uTone.y;
  float soft = 0.8 + uSoft.w;
  vec2 v = vec2(0.0, 0.0);
  // An arch: two fine lines around a doorway, with a sun in it.
  vec2 q = p - vec2(mix(46.0, 124.0, wide), -30.0) - uLean * 7.0;
  float r = q.y < 0.0 ? length(q) : abs(q.x);
  float low = 1.0 - smoothstep(190.0 - soft, 190.0 + soft, q.y);
  float door = (1.0 - smoothstep(-soft, soft, r - 106.0)) * low;
  v = mix(v, vec2(0.22 - 0.16 * clamp((q.y + 106.0) / 280.0, 0.0, 1.0), 1.0), door);
  for (int i = 0; i < 2; i++) {
    float rad = 128.0 + float(i) * 20.0;
    float line = (1.0 - smoothstep(0.4, 1.6 + soft, abs(r - rad))) * low;
    v = mix(v, vec2(0.46 - float(i) * 0.18, 1.0), line);
  }
  float sun = 1.0 - smoothstep(-soft, soft, length(q - vec2(0.0, -30.0)) - 42.0);
  v = mix(v, vec2(0.74 - 0.4 * clamp((q.y + 72.0) / 90.0, 0.0, 1.0), 1.0), sun);
  // A screen of dots.
  vec2 h = p - vec2(mix(-96.0, -250.0, wide), 92.0) - uLean * 11.0;
  float fall = 1.0 - clamp(length(h) / 96.0, 0.0, 1.0);
  if (fall > 0.0) {
    vec2 cell = mod(h, 10.0) - 5.0;
    float dot_ = 1.0 - smoothstep(-soft * 0.6, soft * 0.6 + 0.6, length(cell) - 4.6 * sqrt(fall));
    dot_ = mix(dot_, fall * 0.5, clamp(uSoft.w / 12.0, 0.0, 1.0));
    v = mix(v, vec2(0.86, 1.0), dot_ * 0.75);
  }
  // A sphere, lit from the key lamp, with its soft shadow on the wall.
  vec2 s = p - vec2(mix(-92.0, -232.0, wide), -160.0) - uLean * 16.0;
  vec2 to = normalize(uLampA.xy - vec2(-92.0, -160.0) + vec2(0.001));
  float shadow = 1.0 - smoothstep(-34.0 - soft, 34.0 + soft, length(s + to * 34.0) - 60.0);
  v = mix(v, vec2(0.0, 1.0), shadow * 0.6);
  float ball = 1.0 - smoothstep(-soft, soft, length(s) - 62.0);
  if (ball > 0.0) {
    vec2 n = s / 62.0;
    float z = sqrt(max(1.0 - dot(n, n), 0.0));
    float lit = max(dot(vec3(n, z), normalize(vec3(to, 0.55))), 0.0);
    float tone = 0.05 + 0.62 * lit * lit + 0.35 * pow(lit, 24.0);
    v = mix(v, vec2(tone, 1.0), ball);
  }
  return v;
}

// The cone of one lamp through the haze, and the bloom around it.
vec3 haze(vec2 p, vec4 lamp, vec3 hue) {
  vec2 q = p - lamp.xy;
  vec2 axis = normalize(-lamp.xy + vec2(0.001));
  float along = dot(q, axis);
  float ahead = max(along, 0.0);
  float off = abs(q.x * axis.y - q.y * axis.x);
  float cone = exp(-off * off / (900.0 + ahead * ahead * 0.20)) * smoothstep(-20.0, 30.0, along) * exp(-ahead / 210.0);
  float bloom = exp(-dot(q, q) / 1500.0);
  // And a broad wash from its side, so that a lamp is missed when it goes out.
  float wash = exp(-dot(q, q) / 70000.0);
  return hue * lamp.z * (cone * 0.055 + bloom * 0.12 + wash * 0.022);
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 p = (frag - uMiddle) / uCamera.w;
  p = p / uCamera.z - uCamera.xy;
  float day = uTone.x;
  float below = smoothstep(FLOOR - 1.5, FLOOR + 1.5, p.y);

  // The black studio: a breath of light in the haze around the middle.
  vec3 night = vec3(0.014, 0.015, 0.018);
  night += vec3(0.030, 0.031, 0.036) * exp(-dot(p - vec2(0.0, -60.0), p - vec2(0.0, -60.0)) / 60000.0) * clamp(uLampA.z + uLampB.z, 0.0, 1.0);
  // The cyclorama: white that falls off towards the corners and the sweep of the floor.
  vec3 white = vec3(0.93, 0.928, 0.922);
  white -= 0.10 * smoothstep(20.0, 360.0, abs(p.y + 80.0));
  white -= 0.07 * exp(-abs(p.y - FLOOR - 30.0) / 70.0);
  vec3 c = mix(night, white, day);

  // The lamps in the haze.
  c += (1.0 - day) * (haze(p, uLampA, uKey.rgb) +
      haze(p, uLampB, mix(vec3(0.72, 0.82, 1.0), vec3(0.1, 0.8, 1.0), uNeon.x)) +
      haze(p, uLampC, mix(vec3(1.0, 0.72, 0.38), vec3(1.0, 0.2, 0.7), uNeon.y)));

  if (uSoft.z > 0.0) {
    vec2 a = art(p);
    // Ink on white: the same shapes, turned over and quieter.
    vec3 dark = vec3(a.x * 0.62);
    vec3 light = vec3(0.93 - a.x * 0.78);
    c = mix(c, mix(dark, light, day), a.y * uSoft.z * (1.0 - below * 0.85));
  }

  if (day > 0.001) {
    vec3 lit = inRoom(p, c, uLampA, mix(uKey.rgb, uKey.rgb * uKey.rgb * uKey.rgb, 0.8));
    lit = inRoom(p, lit, uLampB, vec3(0.50, 0.68, 1.0));
    lit = inRoom(p, lit, uLampC, vec3(1.0, 0.68, 0.30));
    c = mix(c, lit, day);
  }

  vec3 glow = shine(p);
  // The mirror floor.
  if (below > 0.0 && uTone.z > 0.0) {
    float depth = p.y - FLOOR;
    vec2 m = vec2(p.x, FLOOR - depth);
    float rings = 0.0;
    if (uRipple.y > 0.0) {
      float r = length(vec2(p.x, depth * 3.6 - 6.0));
      float front = uRipple.x * 92.0;
      float in_ = smoothstep(-6.0, 10.0, front - r);
      rings = sin((front - r) * 0.17) * in_ * exp(-max(front - r, 0.0) / 95.0) * exp(-uRipple.x * 0.42) * exp(-r / 340.0) * uRipple.y;
    }
    m += vec2(rings * 12.0 * sign(p.x + 0.001), rings * 34.0);
    vec3 mirrored = shine(m) * exp(-depth / 170.0) * 0.62;
    vec3 floor_ = mix(vec3(0.008, 0.009, 0.012), white * 0.93, day) + mirrored * (1.0 - day);
    floor_ += vec3(0.75, 0.80, 0.90) * pow(max(rings, 0.0), 2.0) * 0.55 * (1.0 - day);
    floor_ += vec3(0.05) * max(rings, 0.0) * (1.0 - day);
    // The edge where the floor begins catches a little light.
    floor_ += vec3(0.09) * exp(-depth / 2.0) * exp(-p.x * p.x / 40000.0) * (1.0 - day);
    c = mix(c, floor_, below * uTone.z);
    glow *= 1.0 - below * uTone.z;
  }
  // Light adds on black; on white the tubes colour the wall.
  c = mix(c + glow, mix(c, c * (0.55 + glow), clamp(dot(glow, vec3(0.5)), 0.0, 1.0)), day);

  // The iris.
  c *= mix(uKey.a, min(uKey.a, 1.05) * 0.4 + 0.6, day);

  vec2 uv = frag / uSize - 0.5;
  float v = smoothstep(0.30, 0.86, length(uv * vec2(1.05, 0.92)));
  c *= 1.0 - v * mix(0.55, 0.16, day);
  c += (hash(frag) - 0.5) / 200.0;
  fragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}
