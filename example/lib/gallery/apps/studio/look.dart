/// What the set of Studio shows in one frame, and how it is painted: the set itself, the
/// light on the edges of the glass, the lamps on their rail and the grain.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../../design/tokens.dart' hide Type;
import 'film.dart';
import 'rig.dart';

/// The one accent.
const Color amber = Color(0xFFFFB454);

/// A piece as it is on the screen.
@immutable
class Shape {
  const Shape(this.rect, this.radius, this.exponent);

  final Rect rect;
  final double radius, exponent;
}

/// All that the painters draw: the film, as the viewer has changed it.
class Scene {
  Scene(this.stage);

  Stage stage;
  double time = 0;
  double day = 0;
  List<double> neon = <double>[0, 0, 0];
  double art = 0, focus = 0, softX = -330, soft = 0;
  double floor = 0, strips = 0, ripple = 0, rippleAge = 0;
  double edge = 0, zoom = 1, letterbox = 1;
  Offset pan = Offset.zero, lean = Offset.zero;
  List<double> lampAngle = <double>[-112, 112, 150];
  List<double> lampPower = <double>[0, 0, 0];
  List<Shape> shapes = const <Shape>[];
  double spacing = 20;

  double iris = restingIris, kelvin = 5600, fill = 1, sequence = 0;

  /// How bright the set is.
  double get exposure => exposureOf(iris);

  /// How visible the lamps and their rail are.
  double rail = 0;

  /// Where lamp [i] is on the screen.
  Offset lampAt(int i) => stage.toScreen(stage.lamp(lampAngle[i]));

  Color lampColor(int i) => switch (i) {
    0 => kelvinColor(kelvin),
    1 => Color.lerp(const Color(0xFFBFD2FF), const Color(0xFF23D7FF), neon[0])!,
    _ => Color.lerp(amber, const Color(0xFFFF36B4), neon[1])!,
  };
}

/// The shader of the set, the word behind it and the grain, loaded once.
abstract final class StudioAssets {
  static ui.FragmentProgram? set;
  static ui.Image? grain;
  static ui.Image? word, wordSoft;
  static Future<void>? _loading;

  static Future<void> load() => _loading ??= _load();

  static Future<void> _load() async {
    final ui.FragmentProgram program = await ui.FragmentProgram.fromAsset(
      'shaders/studio.frag',
    );
    grain = _noise();
    word = _word(0);
    wordSoft = _word(7);
    set = program;
  }

  // Specks of black and white, to be tiled.
  static ui.Image _noise() {
    const int side = 160;
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    final math.Random random = math.Random(7);
    for (final Color color in const <Color>[
      Color(0x0CFFFFFF),
      Color(0x16000000),
    ]) {
      final Float32List at = Float32List(3600);
      for (int i = 0; i < at.length; i++) {
        at[i] = random.nextInt(side) + 0.5;
      }
      canvas.drawRawPoints(
        ui.PointMode.points,
        at,
        Paint()
          ..color = color
          ..strokeWidth = 1,
      );
    }
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(side, side);
    picture.dispose();
    return image;
  }

  // One word in outline, 900 wide, drawn once and once more out of focus.
  static ui.Image _word(double blur) {
    final TextPainter text = TextPainter(
      text: TextSpan(
        text: 'FORM',
        style: TextStyle(
          fontFamily: textFamily,
          fontSize: 300,
          height: 1,
          letterSpacing: -10,
          fontWeight: FontWeight.w900,
          fontVariations: const <FontVariation>[FontVariation('wght', 900)],
          color: const Color(0xFFFFFFFF),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    if (blur > 0) {
      canvas.saveLayer(
        null,
        Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      );
    }
    // An outline: a wide line, with all of the letters cut out of it. The font's letters are
    // made of parts that lie on each other, which a plain outline would show.
    final TextPainter line = TextPainter(
      text: TextSpan(
        text: 'FORM',
        style: TextStyle(
          fontFamily: textFamily,
          fontSize: 300,
          height: 1,
          letterSpacing: -10,
          fontWeight: FontWeight.w900,
          fontVariations: const <FontVariation>[FontVariation('wght', 900)],
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..color = const Color(0xFFFFFFFF),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final Offset at = Offset((900 - text.width) / 2, 30);
    canvas.saveLayer(null, Paint());
    line.paint(canvas, at);
    canvas.saveLayer(null, Paint()..blendMode = BlendMode.dstOut);
    text.paint(canvas, at);
    canvas
      ..restore()
      ..restore();
    line.dispose();
    if (blur > 0) canvas.restore();
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(900, 360);
    picture.dispose();
    text.dispose();
    return image;
  }
}

/// What lies behind the glass: the set.
class SetPainter extends CustomPainter {
  SetPainter(this.scene, Listenable repaint) : super(repaint: repaint);

  final Scene scene;
  ui.FragmentShader? _shader;

  @override
  void paint(Canvas canvas, Size size) {
    final ui.FragmentProgram? program = StudioAssets.set;
    if (program == null || size.isEmpty) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = const Color(0xFF040405),
      );
      return;
    }
    final Stage stage = scene.stage;
    final ui.FragmentShader shader = _shader ??= program.fragmentShader();
    final List<double> values = <double>[
      size.width,
      size.height,
      stage.middle.dx,
      stage.middle.dy,
      scene.pan.dx - scene.lean.dx * 5,
      scene.pan.dy - scene.lean.dy * 4,
      scene.zoom,
      stage.unit,
      scene.day,
      stage.wide ? 1 : 0,
      scene.floor,
      scene.strips,
      scene.softX,
      scene.soft,
      scene.art,
      scene.focus,
      scene.rippleAge,
      scene.ripple,
      0,
      0,
      ...scene.neon,
      0,
      for (int i = 0; i < 3; i++) ...<double>[
        stage.lamp(scene.lampAngle[i]).dx,
        stage.lamp(scene.lampAngle[i]).dy,
        scene.lampPower[i],
        0,
      ],
      scene.lean.dx,
      scene.lean.dy,
      ...<double>[
        kelvinColor(scene.kelvin).r,
        kelvinColor(scene.kelvin).g,
        kelvinColor(scene.kelvin).b,
        scene.exposure,
      ],
      ..._pieces(),
    ];
    for (int i = 0; i < values.length; i++) {
      shader.setFloat(i, values[i]);
    }
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
    _words(canvas);
  }

  // Where the pieces are, as the shader sees the set, for the shadows that the lamps throw.
  List<double> _pieces() {
    final Stage stage = scene.stage;
    return <double>[
      for (int i = 0; i < pieceCount; i++)
        if (i < scene.shapes.length) ...<double>[
          ((scene.shapes[i].rect.center.dx - stage.middle.dx) / stage.unit) /
                  scene.zoom -
              scene.pan.dx,
          ((scene.shapes[i].rect.center.dy - stage.middle.dy) / stage.unit) /
                  scene.zoom -
              scene.pan.dy,
          scene.shapes[i].rect.width / 2 / stage.unit / scene.zoom,
          scene.shapes[i].rect.height / 2 / stage.unit / scene.zoom,
        ] else ...<double>[0, 0, 0, 0],
    ];
  }

  // A great word in the middle distance, which a focus pull brings out.
  void _words(Canvas canvas) {
    final ui.Image? sharp = StudioAssets.word, soft = StudioAssets.wordSoft;
    if (sharp == null || soft == null || scene.art <= 0.01) return;
    final Stage stage = scene.stage;
    final double width = (stage.wide ? 700.0 : 372.0) * stage.unit * scene.zoom;
    final Rect to = Rect.fromCenter(
      center: stage.toScreen(
        (scene.pan + Offset(0, stage.wide ? -132 : -232)) * scene.zoom -
            scene.lean * 9,
      ),
      width: width,
      height: width * 0.4,
    );
    final double out = (scene.focus / 14).clamp(0.0, 1.0);
    final Color ink = Color.lerp(
      const Color(0xFFFFFFFF),
      const Color(0xFF000000),
      scene.day,
    )!;
    for (final (ui.Image image, double share) in <(ui.Image, double)>[
      (sharp, 1 - out),
      (soft, out),
    ]) {
      final double alpha = share * scene.art * 0.42;
      if (alpha <= 0.01) continue;
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, 900, 360),
        to,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(
            ink.withValues(alpha: alpha),
            BlendMode.srcIn,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(SetPainter old) => old.scene != scene;
}

/// A point of an outline and the way it faces.
typedef EdgePoint = ({Offset at, Offset normal});

/// The outline of [shape], as the glass draws it, about every [step] pixels.
List<EdgePoint> outlineOf(Shape shape, {double step = 9}) {
  final Rect r = shape.rect;
  final ({double size, double exponent}) corner = SuperellipsePath.corner(
    shape.radius,
    shape.exponent,
    r.shortestSide / 2,
  );
  final double c = corner.size, n = corner.exponent;
  final List<EdgePoint> out = <EdgePoint>[];
  void straight(Offset a, Offset b, Offset normal) {
    final int count = ((b - a).distance / step).ceil();
    for (int i = 1; i < count; i++) {
      out.add((at: Offset.lerp(a, b, i / count)!, normal: normal));
    }
  }

  // Clockwise from the top right corner.
  final List<Offset> centres = <Offset>[
    Offset(r.right - c, r.top + c),
    Offset(r.right - c, r.bottom - c),
    Offset(r.left + c, r.bottom - c),
    Offset(r.left + c, r.top + c),
  ];
  const List<Offset> signs = <Offset>[
    Offset(1, -1),
    Offset(1, 1),
    Offset(-1, 1),
    Offset(-1, -1),
  ];
  final int turns = (c * math.pi / 2 / step).ceil().clamp(6, 22);
  for (int k = 0; k < 4; k++) {
    final Offset sign = signs[k];
    for (int i = 0; i <= turns; i++) {
      final double a = (k.isEven ? 1 - i / turns : i / turns) * math.pi / 2;
      // By the angle seen from the corner's centre, which spaces the points evenly.
      final double cos = math.cos(a).abs(), sin = math.sin(a).abs();
      final double far = math
          .pow(math.pow(cos, n) + math.pow(sin, n), -1 / n)
          .toDouble();
      final double x = cos * far, y = sin * far;
      final Offset grad = Offset(
        math.pow(x, n - 1).toDouble() * sign.dx,
        math.pow(y, n - 1).toDouble() * sign.dy,
      );
      out.add((
        at: centres[k] + Offset(x * c * sign.dx, y * c * sign.dy),
        normal: grad / math.max(grad.distance, 1e-6),
      ));
    }
    switch (k) {
      case 0:
        straight(
          Offset(r.right, r.top + c),
          Offset(r.right, r.bottom - c),
          const Offset(1, 0),
        );
      case 1:
        straight(
          Offset(r.right - c, r.bottom),
          Offset(r.left + c, r.bottom),
          const Offset(0, 1),
        );
      case 2:
        straight(
          Offset(r.left, r.bottom - c),
          Offset(r.left, r.top + c),
          const Offset(-1, 0),
        );
      case 3:
        straight(
          Offset(r.left + c, r.top),
          Offset(r.right - c, r.top),
          const Offset(0, -1),
        );
    }
  }
  return out;
}

/// How far [p] is outside [shape]; less than nothing inside it.
double distanceTo(Shape shape, Offset p) {
  final Rect r = shape.rect;
  final ({double size, double exponent}) corner = SuperellipsePath.corner(
    shape.radius,
    shape.exponent,
    r.shortestSide / 2,
  );
  final double qx = (p.dx - r.center.dx).abs() - r.width / 2 + corner.size;
  final double qy = (p.dy - r.center.dy).abs() - r.height / 2 + corner.size;
  if (qx <= 0 || qy <= 0) return math.max(qx, qy) - corner.size;
  final double n = corner.exponent;
  return math.pow(math.pow(qx, n) + math.pow(qy, n), 1 / n) - corner.size;
}

/// How much of the edge at [at] of shape [own] is outline of the merged glass: none where
/// another piece is near enough to flow into it.
double freeEdge(List<Shape> shapes, int own, Offset at, double spacing) {
  double free = 1;
  for (int j = 0; j < shapes.length && free > 0; j++) {
    if (j == own) continue;
    final double d = distanceTo(shapes[j], at);
    // Of two that lie exactly on each other one keeps its line.
    if (j > own && shapes[j].rect == shapes[own].rect) continue;
    final double u = ((d - spacing * 0.12) / (spacing * 0.75)).clamp(0.0, 1.0);
    free *= u * u * (3 - 2 * u);
  }
  return free;
}

/// The light on the edges: for every lamp a streak with a thin core and a soft glow, where the
/// outline faces it.
class EdgeLightPainter extends CustomPainter {
  EdgeLightPainter(this.scene, Listenable repaint) : super(repaint: repaint);

  final Scene scene;

  // Across the edge: how far, inwards negative, and how strong.
  static const List<double> _across = <double>[-7, -1.6, -0.2, 1.2, 8];
  static const List<double> _share = <double>[0, 0.30, 1, 0.22, 0];

  @override
  void paint(Canvas canvas, Size size) {
    if (scene.edge <= 0.01) return;
    final Stage stage = scene.stage;
    final List<Offset> points = <Offset>[];
    final List<Color> colors = <Color>[];
    final List<Offset> lamps = <Offset>[
      for (int l = 0; l < 3; l++) scene.lampAt(l),
    ];
    final double floor = stage
        .toScreen(Offset(0, (floorY + scene.pan.dy) * scene.zoom))
        .dy;
    final double day = scene.day;
    for (int i = 0; i < scene.shapes.length; i++) {
      final Shape shape = scene.shapes[i];
      if (shape.rect.shortestSide < 4) continue;
      final List<EdgePoint> edge = outlineOf(shape);
      final double thin = (shape.rect.shortestSide / 90).clamp(0.45, 1.0);
      // How far this piece is from the middle of each lamp's look at it.
      final List<Offset> from = <Offset>[
        for (final Offset lamp in lamps) lamp - shape.rect.center,
      ];
      final List<Color> at = <Color>[];
      for (final EdgePoint p in edge) {
        final double free = freeEdge(scene.shapes, i, p.at, scene.spacing);
        double r = 0, g = 0, b = 0, a = 0;
        if (free > 0) {
          for (int l = 0; l < 3; l++) {
            final double power = scene.lampPower[l];
            if (power <= 0.01) continue;
            // The lamp is near enough for its angle to change along an edge.
            final Offset to = from[l] * 0.9 - (p.at - shape.rect.center);
            final double facing =
                (to.dx * p.normal.dx + to.dy * p.normal.dy) /
                math.max(to.distance, 1);
            final double front = facing > 0
                ? math.pow(facing, 9).toDouble()
                : 0;
            final double back = facing < 0
                ? math.pow(-facing, 22).toDouble() * 0.4
                : 0;
            final double w = (front + back) * power;
            if (w <= 0.003) continue;
            final Color c = scene.lampColor(l);
            r += c.r * w;
            g += c.g * w;
            b += c.b * w;
            a += w;
          }
        }
        // A whisper of line everywhere, so that a shape reads as one.
        final double base = 0.06 * free;
        final double all = a + base;
        final Color hue = all <= 0
            ? const Color(0x00000000)
            : Color.from(
                alpha: (all * scene.edge * free).clamp(0.0, 1.0),
                red: ((r + base) / all).clamp(0.0, 1.0),
                green: ((g + base) / all).clamp(0.0, 1.0),
                blue: ((b + base) / all).clamp(0.0, 1.0),
              );
        // On white the streaks are bright with a fine dark line in them.
        at.add(hue);
      }
      for (int k = 0; k < edge.length; k++) {
        final int m = (k + 1) % edge.length;
        if (at[k].a <= 0.004 && at[m].a <= 0.004) continue;
        _ribbon(points, colors, edge[k], edge[m], at[k], at[m], thin, 1, day);
        // Its picture in the mirror floor.
        if (scene.floor > 0.05 && edge[k].at.dy < floor + 2) {
          final double deep = floor - edge[k].at.dy;
          if (deep < 220 * stage.unit) {
            EdgePoint mirrored(EdgePoint p) => (
              at: Offset(p.at.dx, 2 * floor - p.at.dy),
              normal: Offset(p.normal.dx, -p.normal.dy),
            );
            _ribbon(
              points,
              colors,
              mirrored(edge[k]),
              mirrored(edge[m]),
              at[k],
              at[m],
              thin * 1.4,
              0.22 * scene.floor * (1 - math.max(0, deep) / (220 * stage.unit)),
              day,
            );
          }
        }
      }
    }
    // In small batches: on the web the renderer copies each through a small stack, which a
    // long list breaks.
    final Paint paint = Paint()
      ..blendMode = day > 0.5 ? BlendMode.srcOver : BlendMode.plus;
    for (int i = 0; i < points.length; i += _batch) {
      final int end = math.min(i + _batch, points.length);
      final ui.Vertices vertices = ui.Vertices(
        ui.VertexMode.triangles,
        points.sublist(i, end),
        colors: colors.sublist(i, end),
      );
      canvas.drawVertices(vertices, BlendMode.dst, paint);
      vertices.dispose();
    }
  }

  // Points in a batch, a whole number of triangles.
  static const int _batch = 1200;

  void _ribbon(
    List<Offset> points,
    List<Color> colors,
    EdgePoint a,
    EdgePoint b,
    Color ca,
    Color cb,
    double thin,
    double strength,
    double day,
  ) {
    // On white a line of shade says more than one of light.
    final Color ink = Color.lerp(const Color(0xFF000000), amber, 0.25)!;
    Color shade(Color c, double share) {
      final Color hue = day > 0 ? Color.lerp(c, ink, day * 0.8)! : c;
      return hue.withValues(alpha: c.a * share * strength * (1 - day * 0.62));
    }

    for (int s = 0; s < _across.length - 1; s++) {
      final Offset a0 = a.at + a.normal * (_across[s] * thin);
      final Offset a1 = a.at + a.normal * (_across[s + 1] * thin);
      final Offset b0 = b.at + b.normal * (_across[s] * thin);
      final Offset b1 = b.at + b.normal * (_across[s + 1] * thin);
      final Color ca0 = shade(ca, _share[s]), ca1 = shade(ca, _share[s + 1]);
      final Color cb0 = shade(cb, _share[s]), cb1 = shade(cb, _share[s + 1]);
      points.addAll(<Offset>[a0, a1, b1, a0, b1, b0]);
      colors.addAll(<Color>[ca0, ca1, cb1, ca0, cb1, cb0]);
    }
  }

  @override
  bool shouldRepaint(EdgeLightPainter old) => old.scene != scene;
}

/// The lamps on their rail, the letterbox and the grain of the film.
class LampPainter extends CustomPainter {
  LampPainter(this.scene, Listenable repaint, {this.grain = true})
    : super(repaint: repaint);

  final Scene scene;
  final bool grain;

  @override
  void paint(Canvas canvas, Size size) {
    final Stage stage = scene.stage;
    final Color ink = Color.lerp(
      const Color(0xFFFFFFFF),
      const Color(0xFF000000),
      scene.day,
    )!;
    final double rail = scene.rail;
    if (rail > 0.01) {
      final Size half = stage.rail * stage.unit;
      final Paint line = Paint()
        ..color = ink.withValues(alpha: 0.10 * rail)
        ..strokeWidth = 1;
      // A rail of fine marks, closer together where a lamp is.
      for (int d = 0; d < 360; d += 3) {
        final double a = d * math.pi / 180;
        final Offset way = Offset(math.sin(a), -math.cos(a));
        final Offset at =
            stage.middle + Offset(way.dx * half.width, way.dy * half.height);
        double near = 0;
        for (int l = 0; l < 3; l++) {
          final double off = ((d - scene.lampAngle[l] + 540) % 360 - 180).abs();
          near = math.max(near, (1 - off / 24) * scene.lampPower[l]);
        }
        line.color = ink.withValues(alpha: (0.09 + 0.34 * near) * rail);
        final double long = d % 15 == 0 ? 7 : 3;
        canvas.drawLine(at - way * (long / 2), at + way * (long / 2), line);
      }
      for (int l = 0; l < 3; l++) {
        // A lamp does not lie over the glass and what it carries.
        double clear = 1;
        for (final Shape shape in scene.shapes) {
          clear = math.min(
            clear,
            ((distanceTo(shape, scene.lampAt(l)) - 4) / 26).clamp(0.0, 1.0),
          );
        }
        _lamp(canvas, l, ink, rail * (0.12 + 0.88 * clear));
      }
    }
    final double bar = size.height * 0.055 * scene.letterbox;
    if (bar > 0.2) {
      final Paint black = Paint()..color = const Color(0xFF000000);
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, bar), black);
      canvas.drawRect(
        Rect.fromLTWH(0, size.height - bar, size.width, bar),
        black,
      );
    }
    final ui.Image? noise = StudioAssets.grain;
    if (grain && noise != null) {
      // Twelve places a second, as film has grain of its own in every picture.
      final int n = (scene.time * 24).floor();
      final Matrix4 at = Matrix4.translationValues(
        (n * 61 % 160).toDouble(),
        (n * 97 % 160).toDouble(),
        0,
      );
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = ui.ImageShader(
            noise,
            TileMode.repeated,
            TileMode.repeated,
            at.storage,
          ),
      );
    }
  }

  // A small softbox that looks at the middle.
  void _lamp(Canvas canvas, int l, Color ink, double rail) {
    final Offset at = scene.lampAt(l);
    final double power = scene.lampPower[l];
    final Offset way = scene.stage.middle - at;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(math.atan2(way.dy, way.dx));
    final Color color = scene.lampColor(l);
    final double s = scene.stage.unit.clamp(0.8, 1.25);
    canvas.scale(s);
    canvas.drawCircle(
      const Offset(3, 0),
      20,
      Paint()
        ..shader = ui.Gradient.radial(const Offset(3, 0), 20, <Color>[
          color.withValues(alpha: 0.35 * power * rail),
          color.withValues(alpha: 0),
        ]),
    );
    // Its body and its face.
    canvas.drawPath(
      Path()
        ..moveTo(-9, -4)
        ..lineTo(1, -11)
        ..lineTo(1, 11)
        ..lineTo(-9, 4)
        ..close(),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF17171A),
          const Color(0xFFA9A8A2),
          scene.day,
        )!.withValues(alpha: rail),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-9, -4)
        ..lineTo(1, -11)
        ..lineTo(1, 11)
        ..lineTo(-9, 4)
        ..close(),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = ink.withValues(alpha: 0.35 * rail),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(1, -11, 3.5, 22),
        const Radius.circular(2),
      ),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF3A3A40),
          color,
          power,
        )!.withValues(alpha: rail),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(LampPainter old) => old.scene != scene;
}
