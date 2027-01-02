// The outlines of merged glass. Up to 12 boxes with continuous corners, in the coordinates of
// GlassMerge, uploaded by lib/src/engine/glass_merge.dart. The glass and its shadow both take
// the joined outline from here, so that the shadow starts exactly where the glass ends.
// Needs liquid_glass_design_common.glsl above it.

#define GLASS_SHAPES 12

uniform vec4 uMerge;                // number of shapes, how far they reach for each other, round corner deep inside, 0
uniform vec4 uShape[GLASS_SHAPES];  // middle, half width and height
uniform vec4 uForm[GLASS_SHAPES];   // corner size, corner exponent, how visible, 0
uniform vec4 uColours[GLASS_SHAPES];

// The direction out of the capsule that fills a box, which turns smoothly and fades out deep
// inside. Only for finding out whether two shapes face each other.
vec2 facing(vec2 d, vec2 h) {
  float r = max(min(h.x, h.y), 1.0);
  vec2 away = d - clamp(d, r - h, h - r);
  return away / max(length(away), r * 0.5);
}

// How far two shapes reach for each other here: fully where they face each other, hardly where
// their edges run alongside, so that a row of shapes gets a neck and no belly.
float reaching(vec2 a, vec2 b) {
  float w = 0.5 - 0.5 * dot(a, b);
  return max(uMerge.y * mix(0.06, 1.0, w * w), 0.001);
}

// The smooth union at p: the distance to its outline (negative inside), how visible it is there,
// and the slope of the distance. With `roughly` the corners are plain arcs, which is cheaper and
// near enough for something as soft as a dropped shadow.
vec4 joined(vec2 p, bool roughly) {
  float d = 1e5;
  float seen = 0.0;
  vec2 face = vec2(0.0, 1.0);
  vec2 slope = vec2(0.0); // shorter than 1 where shapes pull from opposite sides
  for (int i = 0; i < GLASS_SHAPES; i++) {
    if (float(i) >= uMerge.x) {
      break;
    }
    vec4 s = uShape[i];
    vec2 q = p - s.xy;
    vec2 off = abs(q) - s.zw;
    // Too far off to change anything.
    if (max(off.x, off.y) > min(d, 1e4) + uMerge.y) {
      continue;
    }
    vec4 form = uForm[i];
    vec3 a;
    if (roughly) {
      // The arc that passes through the same point of the corner.
      float r = min(form.x * (1.0 - exp2(-1.0 / form.y)) / 0.29289, min(s.z, s.w));
      vec2 c = off + r;
      a = vec3(min(max(c.x, c.y), 0.0) + length(max(c, 0.0)) - r, 0.0, 0.0);
    } else {
      a = outline(q, s.zw, form.x, form.y);
    }
    vec2 way = facing(q, s.zw);
    float k = reaching(face, way);
    float h = clamp(0.5 + 0.5 * (d - a.x) / k, 0.0, 1.0);
    d = mix(d, a.x, h) - k * h * (1.0 - h);
    face = mix(face, way, h);
    slope = mix(slope, a.yz, h);
    seen = mix(seen, form.z, h);
  }
  return vec4(d, seen, slope);
}
