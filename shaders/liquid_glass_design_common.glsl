// What the shaders of single and of merged glass share.

// Distance to the edge (negative inside) and the direction outwards of a box with continuous corners.
vec3 outline(vec2 d, vec2 h, float r, float n) {
  vec2 side = vec2(d.x < 0.0 ? -1.0 : 1.0, d.y < 0.0 ? -1.0 : 1.0);
  vec2 q = abs(d) - h + r;
  if (q.x <= 0.0 || q.y <= 0.0) {
    return q.x > q.y ? vec3(q.x - r, side.x, 0.0) : vec3(q.y - r, 0.0, side.y);
  }
  float l = pow(pow(q.x, n) + pow(q.y, n), 1.0 / n);
  vec2 g = pow(q / l, vec2(n - 1.0));
  float k = max(length(g), 1e-5);
  return vec3((l - r) / k, g / k * side);
}

float grain(vec2 p) {
  return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))) - 0.5;
}

// The colours in white light, from red to violet. Together they are white again.
vec3 colour(float t) {
  return vec3(1.0 - smoothstep(0.2, 0.62, t) + 0.5 * smoothstep(0.78, 1.0, t),
              smoothstep(0.08, 0.42, t) * (1.0 - smoothstep(0.55, 0.92, t)),
              smoothstep(0.46, 0.8, t));
}

// A colour laid into the glass. It keeps the light and dark of what lies behind.
vec3 tinted(vec3 col, vec4 tint) {
  float light = dot(col, vec3(0.299, 0.587, 0.114));
  return mix(col, clamp(tint.rgb * (0.84 + 0.32 * light), 0.0, 1.0), 0.82 * tint.a);
}
