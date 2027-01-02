// The lens of a single piece of glass. `liquid_glass_design_surface.frag` uses it for flat
// glass, and `liquid_glass_design_tilt.frag` defines GLASS_TILT for glass that is turned in
// space: there two homographies lead from a fragment to the glass and from there into the
// picture, and the light and the rim answer to the turn.

// What lies behind a point of the glass.
vec3 behind(vec2 p) {
#ifdef GLASS_TILT
  vec3 v = vec3(p, 1.0);
  vec2 uv = vec2(dot(uPictureX.xyz, v), dot(uPictureY.xyz, v)) / dot(uPictureW.xyz, v) / uSize;
#else
  vec2 uv = (uOrigin + uToPicture.xy * p.x + uToPicture.zw * p.y) / uSize;
#endif
  uv = clamp(uv, vec2(0.0), vec2(1.0));
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return texture(uPicture, uv).rgb;
}

// The point of the glass that is nearest to p, a little inside the outline. With a shared copy
// the picture is blurred under the glass only.
vec2 within(vec2 p) {
  vec2 h = max(uBox.xy - 1.0, vec2(0.0));
  vec2 c = clamp(p, -h, h);
  float r = uBox.z;
  vec2 q = abs(c) - uBox.xy + r;
  if (q.x > 0.0 && q.y > 0.0) {
    float l = pow(pow(q.x, uBox.w) + pow(q.y, uBox.w), 1.0 / uBox.w);
    float most = max(r - 1.0, 0.0);
    if (l > most) {
      c = sign(c) * (uBox.xy - r + q * (most / l));
    }
  }
  return c;
}

// The same as behind(p), also outside of the glass, where the picture may still be sharp.
vec3 around(vec2 p) {
  if (uPrism.w < 0.5) {
    return behind(p);
  }
  float d = 1.6 * uPrism.z;
  return 0.25 * (behind(p + vec2(d, 0.35 * d)) + behind(p - vec2(d, 0.35 * d)) +
                 behind(p + vec2(-0.35 * d, d)) + behind(p - vec2(-0.35 * d, d)));
}

#ifdef GLASS_TILT
#define TAPS 24

// How many times more glass a device px covers at p along n than in the middle.
float stretch(vec2 p, vec2 n) {
  vec3 v = vec3(p, 1.0);
  float w = dot(uPictureW.xyz, v);
  vec2 at = vec2(dot(uPictureX.xyz, v), dot(uPictureY.xyz, v)) / w;
  vec2 along = (vec2(dot(uPictureX.xy, n), dot(uPictureY.xy, n)) - at * dot(uPictureW.xy, n)) / w;
  vec2 middle = vec2(uPictureX.z, uPictureY.z) / uPictureW.z;
  vec2 dx = (vec2(uPictureX.x, uPictureY.x) - middle * uPictureW.x) / uPictureW.z;
  vec2 dy = (vec2(uPictureX.y, uPictureY.y) - middle * uPictureW.y) / uPictureW.z;
  return sqrt(abs(dx.x * dy.y - dx.y * dy.x)) / max(length(along), 1e-4);
}
#endif

// How far the edge has bent the light at this depth, 0 on the flat face and 1 on the outline.
float bending(float depth) {
  float t = clamp(1.0 - depth / max(uEdge.x, 0.001), 0.0, 1.0);
  return 1.0 - pow(max(1.0 - pow(t, uEdge.z), 0.0), 1.0 / uEdge.z);
}

void main() {
  vec2 f = FlutterFragCoord().xy;
#ifdef GLASS_TILT
  vec3 v = vec3(f, 1.0);
  vec2 p = vec2(dot(uLocalX.xyz, v), dot(uLocalY.xyz, v)) / dot(uLocalW.xyz, v);
  // A device px covers more of the glass where it is further away.
  float far = max(dot(uPictureW.xyz, vec3(p, 1.0)) / uPictureW.z, 0.25);
  float px = uBlur.w * far * sqrt(far);
#else
  vec2 p = uToLocal.xy * (f.x - uCenter.x) + uToLocal.zw * (f.y - uCenter.y);
  float px = uBlur.w;
#endif
  vec2 h = uBox.xy;
  vec3 a = outline(p, h, uBox.z, uBox.w);
  float inside = -a.x;
  float body = clamp(0.5 + inside / px, 0.0, 1.0);
  if (body <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }

  // Deep inside a rounder outline takes over, so a wide edge has no creases in its corners.
  vec3 b = outline(p, h, uWave.w, 2.0);
  float deep = smoothstep(0.0, 1.0, inside / max(uBox.z, 1.0));
  float depth = mix(inside, -b.x, deep);
  vec2 n = normalize(mix(a.yz, b.yz, deep) + vec2(1e-5, 0.0));

  // 1. The whole face is a lens: it magnifies, bulges, turns and can ripple.
  vec2 u = abs(p) / h;
  float r = min(pow(pow(u.x, 3.0) + pow(u.y, 3.0), 1.0 / 3.0), 1.0);
  float k = uWarp.x * (1.0 - uWarp.y * (1.0 - pow(max(r, 1e-4), uWarp.z)));
  float turn = uWarp.w * (1.0 - r * r);
  vec2 at = p * k;
  at = vec2(at.x * cos(turn) - at.y * sin(turn), at.x * sin(turn) + at.y * cos(turn));
  if (uWave.x > 0.0) {
    // Folding a wave into itself a few times gives the slow, uneven swell of a liquid.
    vec2 w = p * uWave.y;
    vec2 q = w;
    for (int j = 1; j < 4; j++) {
      float m = float(j);
      q.x += sin(q.y * (0.7 + 0.45 * m) + uWave.z * 0.8 + m * 1.7) / m;
      q.y += cos(q.x * (0.6 + 0.5 * m) + uWave.z * 0.65 + m * 2.3) / m;
    }
    at += (q - w) * 0.55 * uWave.x;
  }

  // 2. The rounded rim bends light much harder: it shows a squeezed strip of what lies further inside.
  float t = clamp(1.0 - depth / max(uEdge.x, 0.001), 0.0, 1.0);
  float bent = bending(depth);
#ifdef GLASS_TILT
  // How much this side of the outline has come towards the eye, and how much it has gone away.
  float lean = dot(n, uTilt.xy) * uTilt.z;
  float nearer = max(lean, 0.0);
  // Seen at an angle, the near side of the slab bends more and the far side less.
  float bend = uEdge.y * (1.0 + 0.4 * lean);
  at += uShift * smoothstep(0.0, max(uEdge.x, 1.0), depth);
#else
  float bend = uEdge.y;
#endif
  at -= n * bent * bend;
  vec2 near = p - uTouch.xy;
  at -= near * uTouch.w * exp(-dot(near, near) / (uTouch.z * uTouch.z));

  // 3. Soft behind the text, clearer on the rim. Where the rim squeezes a lot into one px it
  // needs a matching blur, or it would flicker. The picture is blurred a little already, and
  // eight pairs of samples on a disc do the rest. They also take the colours apart.
#ifdef GLASS_TILT
  // How much glass one device px covers along the way of the bend: more where the turned glass
  // is seen at a slant or from further away.
  float pxn = uBlur.w * stretch(p, n);
  float squeeze = max(abs((bent - bending(depth + pxn)) * bend - k * pxn), k * pxn);
  // Both sides of the px count, the bend is steepest right at the outline.
  squeeze = max(squeeze, abs((bending(depth - 0.5 * pxn) - bending(depth + 0.5 * pxn)) * bend));
  px = max(px, pxn);
#else
  float squeeze = max(abs((bent - bending(depth + px)) * bend - k * px), k * px);
#endif
  float sigma = mix(uBlur.y, uBlur.x, smoothstep(0.0, 1.0, inside / max(uBlur.z, 0.001)));
  sigma = max(sigma, 0.5 * (squeeze - px));
  float reach = 2.0 * sqrt(max(sigma * sigma - uPrism.z * uPrism.z, 0.0));
  float noise = grain(f);
  vec2 way = (at - p) * uPrism.x;
#ifdef GLASS_TILT
  // Where a turned rim squeezes a lot into one px, colours that part would draw it as coloured
  // dashes. So they part less there, and the blur covers all of the squeeze.
  float crowd = uTilt.z * smoothstep(1.0, 4.0, squeeze / max(px, 1e-4));
  way *= 1.0 - 0.75 * crowd;
  sigma = max(sigma, crowd * (squeeze - px));
  float reach2 = 2.0 * sqrt(max(sigma * sigma - uPrism.z * uPrism.z, 0.0));
#endif
  float parted = smoothstep(0.25, 1.5, length(way));
  vec3 sum = vec3(0.0);
  vec3 all = vec3(0.0);
#ifdef GLASS_TILT
  // Seen at a slant the squeezed rim would break up into dashes with so few samples. So there
  // are more, and each also takes its own place within the px along the way of the bend.
  for (int i = 0; i < TAPS; i++) {
    float j = float(i);
    float s = (j + 0.5 + noise * 0.5) / float(TAPS);
    vec3 w = mix(vec3(1.0), colour(s), parted);
    float ring = reach2 * sqrt((mod(j * 7.0 + 3.0, float(TAPS)) + 0.5) / float(TAPS));
    vec2 o = ring * vec2(cos(j * 2.39996), sin(j * 2.39996));
    float part = fract(j * 0.61803 + 0.5) - 0.5;
    float slid = (bending(depth + (1.6 + 2.0 * crowd) * pxn * part) - bent) * bend;
    float other = (bending(depth - (1.6 + 2.0 * crowd) * pxn * part) - bent) * bend;
    vec2 q = at + way * (s * 2.0 - 1.0);
    vec2 one = q + o - n * slid;
    vec2 two = q - o - n * other;
    if (uPrism.w > 0.5) {
      one = within(one);
      two = within(two);
    }
    sum += (behind(one) + behind(two)) * w;
    all += w * 2.0;
  }
#else
  for (int i = 0; i < 8; i++) {
    float j = float(i);
    float s = (j + 0.5 + noise * 0.5) / 8.0;
    vec3 w = mix(vec3(1.0), colour(s), parted);
    float ring = reach * sqrt((mod(j * 5.0 + 2.0, 8.0) + 0.5) / 8.0);
    vec2 o = ring * vec2(cos(j * 1.9416), sin(j * 1.9416));
    vec2 q = at + way * (s * 2.0 - 1.0);
    vec2 one = q + o;
    vec2 two = q - o;
    if (uPrism.w > 0.5) {
      one = within(one);
      two = within(two);
    }
    sum += (behind(one) + behind(two)) * w;
    all += w * 2.0;
  }
#endif
  vec3 col = sum / all;

  if (uEdge.w > 0.0) {
    col = mix(col, around(p + n * (inside * 2.2 + 3.0)), uEdge.w * t * t * t);
  }

  // Glass takes light away by its thickness, and towards the edge it gets thinner.
  col = mix(vec3(0.5), col, uBody.x);
  float thick = mix(1.0, 1.0 - bent, uPrism.y);
  col = mix(col, vec3(step(0.0, uBody.y)), 1.0 - pow(max(1.0 - abs(uBody.y), 1e-4), thick));

  if (uColour.a > 0.0) {
    col = tinted(col, uColour);
  }

  // 4. The side facing the light is bright, and the far side catches what went through.
  float facing = dot(n, uLight.xy);
  float lit = pow(max(facing, 0.0), uLight.z) + uLight.w * pow(max(-facing, 0.0), uLight.z);
#ifdef GLASS_TILT
  float wide = uRim.y * (1.0 + 0.9 * nearer);
#else
  float wide = uRim.y;
#endif
  float line = smoothstep(0.0, px, inside) *
               (1.0 - smoothstep(wide * 0.5, wide * 0.5 + max(wide * 0.6, px), inside));
  float bevel = t * t * t;
  float dark = uRim.w * (1.0 - min(lit, 1.0));
  col *= 1.0 - dark * (line * 0.9 + bevel * 0.45);
  float bright = uRim.x * line * (0.12 + lit) + uRim.z * bevel * lit * 0.6;

#ifdef GLASS_TILT
  // The side that has come nearer shows the thickness of the glass as a band of lit glass. No
  // side of turned glass gets white: it is brightest towards the lamp and fades along the edge,
  // so what lies behind still shows.
  float toLamp = smoothstep(-1.1, 1.1, dot(p / h, uLight.xy));
  float turned = smoothstep(0.0, 0.6, uTilt.z);
  float slab = 1.0 - smoothstep(0.0, wide * 4.0 + px, inside);
  bright *= mix(1.0, 0.3 + 0.7 * toLamp, turned);
  bright += nearer * min(uRim.x, 1.0) * (0.04 + 0.18 * toLamp) * (slab + 0.4 * bevel);
  bright = min(bright, mix(1.0, 0.22 + 0.5 * toLamp, turned));
  // The lamp stands still, so its soft reflection crosses the face as the glass turns: a wide,
  // soft band across the direction of the light, fainter on the face where the content lies.
  vec2 off = p - uGlare.xy;
  float r2 = max(uGlare.z * uGlare.z, 1.0);
  float along = dot(off, uLight.xy);
  float sheen = exp(-along * along / r2 * 5.0) * exp(-dot(off, off) / r2 * 0.4);
  float face = smoothstep(0.0, uEdge.x * 1.5 + 1.0, depth);
  bright += uGlare.w * 0.34 * sheen * (1.0 - 0.5 * face);
#endif

  // 5. Touch: the glass lights up from the inside, under the finger.
  vec2 g = (p - uGlow.xy) / max(uGlow.z, 1.0);
  bright += uGlow.w * exp(-dot(g, g) * 2.2) * (0.5 + 0.5 * t);
  col = 1.0 - (1.0 - clamp(col, 0.0, 1.0)) * (1.0 - clamp(bright, 0.0, 1.0));

  col = clamp(col + noise * uBody.z, 0.0, 1.0);
  float alpha = body * uBody.w;
  fragColor = vec4(col * alpha, alpha);
}
