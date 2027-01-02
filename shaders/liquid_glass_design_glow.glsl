// The coloured light that neon and lamps throw on glass, drawn over the glass in a pass of its
// own, and only where there is a lamp near. Used by `..._glow.frag` for a single piece and by
// `..._merged_glow.frag`. Uploaded by lib/src/engine/glass_glow.dart.

#define LAMPS 6

uniform vec4 uEdge;        // width of the bevel, one device px, alpha, number of lamps
uniform vec4 uLamp[LAMPS]; // middle and half size of each lamp, where the glass is flat
uniform vec4 uTone[LAMPS]; // colour times intensity, how far it reaches
uniform vec4 uMore[LAMPS]; // how far it lies within the glass (0 beside, 1 under or on it), 0

// p is on the glass, n points out of its nearest edge, `inside` px away.
vec4 lamplight(vec2 p, vec2 n, float inside, vec2 f) {
  float px = uEdge.y;
  float bevelWidth = max(uEdge.x, 1.0);
  float t = clamp(1.0 - inside / bevelWidth, 0.0, 1.0);
  // The lit edge: a crisp line, a soft band beside it and the whole bevel.
  float line = 1.0 - smoothstep(0.6, 0.6 + max(1.8, 2.0 * px), inside);
  float band = exp(-max(inside, 0.0) / (bevelWidth * 0.16 + 2.0));
  float bevel = t * t;
  vec3 sum = vec3(0.0);
  for (int i = 0; i < LAMPS; i++) {
    if (float(i) >= uEdge.w) {
      break;
    }
    vec4 lamp = uLamp[i];
    float reach = max(uTone[i].w, 1.0);
    float within = uMore[i].x;
    vec2 to = clamp(p, lamp.xy - lamp.zw, lamp.xy + lamp.zw) - p;
    float d2 = dot(to, to);
    float r2 = d2 / (reach * reach);
    float fall = max(1.0 - r2, 0.0);
    fall = fall * fall / (1.0 + 3.0 * r2);
    if (fall <= 0.0) {
      continue;
    }
    // Soft close to the lamp, where the direction to it turns quickly.
    float facing = dot(n, to / sqrt(d2 + 100.0));
    // A lamp beside the glass lights the edge that faces it. One behind or on the glass shines
    // into the bevel from the inside.
    float out_ = smoothstep(-0.15, 0.95, facing);
    float in_ = 0.4 + 0.6 * smoothstep(-0.2, 0.95, -facing);
    float side = mix(out_, in_, within);
    float glint = pow(max(facing, 0.0), 8.0) * (1.0 - within);
    float e = line * (side * 1.25 + glint * 0.8) + band * side * 0.55 + bevel * side * 0.22;
    // A faint wash over the face, and a pool of light around a lamp that is under or on it.
    float pool = exp(-d2 / (reach * reach * 0.06));
    e += 0.06 + 0.05 * out_ * (1.0 - within) + 0.14 * within * pool;
    sum += uTone[i].rgb * e * fall;
  }
  // Colours add up like light and never clip hard.
  vec3 lit = 1.0 - exp(-1.5 * sum);
  float most = max(lit.r, max(lit.g, lit.b));
  if (most <= 0.0) {
    return vec4(0.0);
  }
  lit = clamp(lit + grain(f) / 255.0, 0.0, 1.0);
  // Partly added to what is there and partly laid over it: so it shines on dark grounds and
  // still colours light ones.
  return vec4(lit, 0.6 * most) * uEdge.z;
}
