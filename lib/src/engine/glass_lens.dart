import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../geometry/superellipse.dart';
import '../motion/glass_body.dart';
import 'glass_homography.dart';
import 'glass_optical_spec.dart';
import 'glass_pose.dart';

double _lerp(double a, double b, double t) => a + (b - a) * t;

double _smooth(double t) {
  final double x = t.clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

/// How one plane lies in another: turned, scaled, skewed and moved.
@immutable
class GlassPlacement {
  /// Creates a placement from the two columns of its matrix and where the origin goes.
  const GlassPlacement(this.a, this.b, this.c, this.d, this.x, this.y);

  /// The plane part of [m], made [by] times bigger.
  factory GlassPlacement.of(Matrix4 m, [double by = 1]) {
    final List<double> s = m.storage;
    return GlassPlacement(s[0] * by, s[1] * by, s[4] * by, s[5] * by, s[12] * by, s[13] * by);
  }

  /// The same, with the other plane's origin moved to [to] of it.
  GlassPlacement from(Offset to) => GlassPlacement(a, b, c, d, x - to.dx, y - to.dy);

  /// Both planes are the same.
  static const GlassPlacement same = GlassPlacement(1, 0, 0, 1, 0, 0);

  /// First column, second column, origin.
  final double a, b, c, d, x, y;

  /// Where [p] lies in the other plane.
  Offset at(Offset p) => Offset(a * p.dx + c * p.dy + x, b * p.dx + d * p.dy + y);

  /// How many times bigger things are in the other plane.
  double get scale => math.sqrt((a * d - b * c).abs());

  /// The way back.
  GlassPlacement get inverse {
    final double det = a * d - b * c;
    final double k = det.abs() < 1e-9 ? 0 : 1 / det;
    return GlassPlacement(d * k, -b * k, -c * k, a * k, (c * y - d * x) * k, (b * x - a * y) * k);
  }
}

/// What one piece of glass does in one frame: its look, worked out for its size, for how far it
/// has appeared and for how it moves right now.
@immutable
class GlassLens {
  /// Works out the lens of a piece of glass that is [size] big at rest.
  factory GlassLens({
    required GlassOpticalSpec spec,
    required Size size,
    required GlassBody body,
    required double radius,
    required double cornerExponent,
    double? thickness,
    double presence = 1,
    double hoverGlow = 0,
    double hoverLens = 0,
    double time = 0,
    Color? tintColor,
  }) {
    final double room = size.shortestSide;
    final double s = math.pow((thickness ?? room) / 420, 0.6).toDouble().clamp(0.3, 1.2);
    final double k = presence.clamp(0.0, 1.0);
    final double come = _lerp(0.15, 1, k);
    final double soft = _smooth(k * 2.4);
    final double w = size.width * body.scaleX / 2;
    final double h = size.height * body.scaleY / 2;
    final double half = math.min(w, h);
    final ({double size, double exponent}) corner = SuperellipsePath.corner(
      radius * math.min(body.scaleX, body.scaleY),
      cornerExponent,
      half,
    );
    final double edge = math.max(0.001, math.min(spec.edgeWidth * s, room * 0.48));
    final double blur = spec.blurSigma * soft;
    final double preBlur = math.max(spec.rimBlurSigma * soft, blur * 0.47);
    final double alpha = _smooth(k);
    final Offset rest = size.center(Offset.zero);
    final Offset center = rest + body.shift;
    final double pressed = body.glow * 0.2;
    final double hovered = body.hover * hoverGlow;
    final Offset light = (hovered > pressed ? body.hoverAt : body.pressedAt) - center;
    final Offset touch = body.hoverAt - center;
    return GlassLens._(
      center: center,
      half: Size(w, h),
      corner: corner,
      alpha: alpha,
      blur: math.max(blur, preBlur),
      preBlur: preBlur,
      clear: math.max(0.001, spec.clearWidth * s),
      glow: (
        at: light,
        radius: size.longestSide * (hovered > pressed ? 0.5 : 0.55),
        strength: math.max(pressed, hovered),
      ),
      tint: spec.tint * k,
      colour: tintColor == null
          ? const <double>[0, 0, 0, 0]
          : <double>[tintColor.r, tintColor.g, tintColor.b, tintColor.a * k],
      before: <double>[
        w, h, corner.size, corner.exponent, //
        1 / _lerp(1, math.max(spec.zoom, 0.01), k),
        spec.bulge * come,
        math.max(spec.dome, 0.25),
        spec.twistRadians * k,
        edge,
        spec.edgeBend * s * come * body.flex,
        math.max(spec.edgeCurve, 0.5),
        spec.reflect * k,
      ],
      body: <double>[_lerp(1, spec.contrast, k), spec.tint * k, spec.grainOpacity, alpha],
      spread: _lerp(9, 0.7, spec.lightSpread.clamp(0.0, 1.0)),
      far: spec.lightFar,
      after: <double>[
        spec.rimStrength, spec.rimWidth, spec.gloss, spec.innerDark, //
        light.dx,
        light.dy,
        size.longestSide * (hovered > pressed ? 0.5 : 0.55),
        math.max(pressed, hovered),
        touch.dx, touch.dy, 170 * s, body.hover * k * hoverLens,
        spec.waveHeight * s * come * body.flex,
        math.pi * 2 / math.max(spec.waveSize * s, 1),
        time * spec.waveSpeed,
        math.min(half, math.max(corner.size, edge)),
        spec.prism * _lerp(0.24, 0.6, spec.split.clamp(0.0, 1.0)),
        math.min(spec.prism * 2, 1) * k,
      ],
      shadow: <double>[
        spec.shadowOffsetY * s, math.max(1, spec.shadowSize * s), //
        spec.shadowOpacity * alpha, spec.shadowOpacity * 0.45 * alpha,
      ],
    );
  }

  const GlassLens._({
    required this.center,
    required this.half,
    required this.corner,
    required this.alpha,
    required this.blur,
    required this.preBlur,
    required this.clear,
    required this.glow,
    required this.tint,
    required this.colour,
    required List<double> before,
    required List<double> body,
    required double spread,
    required double far,
    required List<double> after,
    required List<double> shadow,
  }) : _before = before,
       _body = body,
       _spread = spread,
       _far = far,
       _after = after,
       _shadow = shadow;

  /// Its middle, from the top left corner at rest.
  final Offset center;

  /// Half its width and height right now.
  final Size half;

  /// How big its corners are and how smooth.
  final ({double size, double exponent}) corner;

  /// How visible it is.
  final double alpha;

  /// The blur in its middle.
  final double blur;

  /// The blur that the picture behind has to have already. The shader adds the rest with a few
  /// samples. More than about twice as much would show them, so the rim is never clearer.
  final double preBlur;

  /// How wide the clearer rim is.
  final double clear;

  /// The light under the pointer.
  final ({Offset at, double radius, double strength}) glow;

  /// How dark or bright its body is, from -1 to 1.
  final double tint;

  /// The tint colour: red, green, blue and how strong it is.
  final List<double> colour;

  final List<double> _before;
  final List<double> _body;
  final double _spread;
  final double _far;
  final List<double> _after;
  final List<double> _shadow;

  /// The width of the bevel that bends light.
  double get edgeWidth => _before[8];

  /// The box it takes up.
  Rect get bounds =>
      Rect.fromCenter(center: center, width: half.width * 2, height: half.height * 2);

  /// Its outline.
  Path get path => SuperellipsePath.fromCorner(bounds, corner);

  /// How far around the glass its picture is read: the blur looks to all sides, and a reflection
  /// outwards.
  double get reach => 2 * blur + _before[8] * 1.2 * _before[11] + 4;

  /// How far its shadow reaches around it.
  double get shadowReach => _shadow[2] <= 0 ? 0 : _shadow[0].abs() + _shadow[1] + 12;

  /// Hands everything to `liquid_glass_design_surface.frag`.
  ///
  /// [toFragments] leads from the glass to what the shader counts as fragments, [toPicture] to the
  /// px of the picture behind, [pixel] is the size of one device pixel on the glass,
  /// [pictureBlur] the blur that the picture has. With [blurredUnderGlassOnly] the picture has that
  /// blur only where the glass is, so the shader takes care with what lies outside.
  void upload(
    ui.FragmentShader shader, {
    required GlassPlacement toFragments,
    required GlassPlacement toPicture,
    required Size picture,
    required double pixel,
    required double pictureBlur,
    required Offset light,
    bool blurredUnderGlassOnly = false,
  }) {
    final List<double> values = uniforms(
      toFragments: toFragments,
      toPicture: toPicture,
      picture: picture,
      pixel: pixel,
      pictureBlur: pictureBlur,
      light: light,
      blurredUnderGlassOnly: blurredUnderGlassOnly,
    );
    for (int i = 0; i < values.length; i++) {
      shader.setFloat(i, values[i]);
    }
  }

  /// The values of [upload], in the order of the shader.
  List<double> uniforms({
    required GlassPlacement toFragments,
    required GlassPlacement toPicture,
    required Size picture,
    required double pixel,
    required double pictureBlur,
    required Offset light,
    bool blurredUnderGlassOnly = false,
  }) {
    final GlassPlacement back = toFragments.inverse;
    final Offset fragment = toFragments.at(center);
    final Offset origin = toPicture.at(center);
    return <double>[
      picture.width,
      picture.height,
      fragment.dx,
      fragment.dy,
      back.a,
      back.b,
      back.c,
      back.d, //
      origin.dx, origin.dy, toPicture.a, toPicture.b, toPicture.c, toPicture.d,
      ..._before,
      blur, preBlur, clear, pixel,
      ..._body,
      light.dx, light.dy, _spread, _far,
      ..._after,
      pictureBlur, blurredUnderGlassOnly ? 1 : 0,
      ...colour,
    ];
  }

  /// The values of `liquid_glass_design_tilt.frag`, in its order, for glass that is turned in
  /// space or seen in perspective.
  ///
  /// [fragmentOf] leads from the glass to fragments and [pictureOf] to picture px, both from the
  /// coordinates of the flat glass in its render box. [pose] turns the light, [light] is where
  /// the lamp is. The rest is as in [upload].
  List<double> tiltUniforms({
    required GlassHomography fragmentOf,
    required GlassHomography pictureOf,
    required Size picture,
    required double pixel,
    required double pictureBlur,
    required Offset light,
    required GlassPose? pose,
    bool blurredUnderGlassOnly = false,
  }) {
    final GlassHomography middle = GlassHomography.move(center);
    final List<double> flat = uniforms(
      toFragments: GlassPlacement.same,
      toPicture: GlassPlacement.same,
      picture: picture,
      pixel: pixel,
      pictureBlur: pictureBlur,
      light: pose?.light(light) ?? light,
      blurredUnderGlassOnly: blurredUnderGlassOnly,
    );
    final Offset near = pose?.nearSide ?? Offset.zero;
    final Offset glare = pose?.glareAt(light, half) ?? Offset.zero;
    // Seen through a slab at an angle, things move a little. Glass that bends nothing has no
    // thickness to do so.
    final Offset shift = (pose?.normal ?? Offset.zero) * math.min(_before[9] * 0.25, 14);
    return <double>[
      picture.width,
      picture.height,
      ...(fragmentOf * middle).inverse.rows,
      ...(pictureOf * middle).rows,
      ...flat.sublist(14),
      near.dx, near.dy, pose?.activity ?? 0, 0, //
      glare.dx, glare.dy, math.max(half.width, half.height) * 0.85, (pose?.glare ?? 0) * alpha,
      shift.dx, shift.dy,
    ];
  }

  /// The values of the shadow shader for glass that is turned, which are drawn through the same
  /// perspective as the glass. It lifts off: the shadow drops further, gets softer and slides
  /// away from the side that came nearer, and the tight one where it touches fades.
  List<double> tiltedShadowValues(GlassPose pose) {
    final List<double> v = shadowValues;
    final double up = pose.raise;
    final double drop = v[6];
    final double soft = v[7];
    final Offset slide = pose.nearSide * (pose.activity * (soft * 0.22 + 5));
    return <double>[
      ...v.sublist(0, 6),
      drop + up * (drop * 0.3 + 7) + slide.dy,
      math.max(1, soft * (1 + 0.35 * up)),
      v[8] * (1 - 0.08 * up),
      (v[9] * (1 - 0.7 * up)).clamp(0.0, 1.0),
      slide.dx,
    ];
  }

  /// How far the shadow of glass that is turned reaches around it.
  double tiltedShadowReach(GlassPose pose) {
    if (_shadow[2] <= 0) return 0;
    final List<double> v = tiltedShadowValues(pose);
    return v[6].abs() + v[7] + v[10].abs() + 12;
  }

  /// What all shapes of merged glass share, in the order of `liquid_glass_design_merged.frag`,
  /// up to its `uMerge`. The lens has to be made for a square of the thickness that the merged
  /// glass has, at the origin.
  List<double> mergedUniforms({
    required GlassPlacement toFragments,
    required GlassPlacement toPicture,
    required Size picture,
    required double pixel,
    required double pictureBlur,
    required Offset light,
    required ({Offset at, double radius, double strength}) glow,
  }) {
    final GlassPlacement back = toFragments.inverse;
    final Offset fragment = toFragments.at(Offset.zero);
    final Offset origin = toPicture.at(Offset.zero);
    return <double>[
      picture.width,
      picture.height,
      fragment.dx,
      fragment.dy,
      back.a,
      back.b,
      back.c,
      back.d, //
      origin.dx, origin.dy, toPicture.a, toPicture.b, toPicture.c, toPicture.d,
      ..._before.sublist(4),
      blur, preBlur, clear, pixel,
      ..._body,
      light.dx, light.dy, _spread, _far,
      ..._after.sublist(0, 4),
      glow.at.dx, glow.at.dy, glow.radius, glow.strength,
      _after[16], _after[17], pictureBlur, 0,
    ];
  }

  /// The values of [uploadShadow], in the order of its shader.
  List<double> get shadowValues => <double>[
    center.dx,
    center.dy,
    half.width,
    half.height,
    corner.size,
    corner.exponent,
    ..._shadow, //
  ];

  /// Hands the shadow to `liquid_glass_design_shadow.frag`.
  void uploadShadow(ui.FragmentShader shader, [GlassPose? pose]) {
    // The last value is how far it slid sideways, which only turned glass does.
    final List<double> values = pose == null
        ? <double>[...shadowValues, 0]
        : tiltedShadowValues(pose);
    for (int i = 0; i < values.length; i++) {
      shader.setFloat(i, values[i]);
    }
  }
}
