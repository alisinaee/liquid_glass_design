// The outlines of merged glass. Up to 12 boxes with continuous corners, in the coordinates of
// GlassMerge, uploaded by lib/src/engine/glass_merge.dart.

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
