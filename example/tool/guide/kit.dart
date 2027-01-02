// The one visual system of the guide's pictures: ground, ink, labels, leader lines, the marks
// of Do and Don't, the finger dot, and the invented content that the glass looks at.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

const Color ground = Color(0xFF0F131B);
const Color panel = Color(0xFF181E29);
const Color ink = Color(0xFFF2F5FA);
const Color quiet = Color(0xFFA9B3C4);
const Color faint = Color(0xFF3A4456);
const Color accent = Color(0xFF6FC3FF);
const Color good = Color(0xFF46D992);
const Color bad = Color(0xFFFF7168);
const String font = 'Geist';

/// Every picture is this wide in logical pixels, which is how wide it is shown in the docs.
const double width = 800;

/// One picture of the guide. A loop takes more than one shot.
class Picture {
  const Picture(this.name, this.draw);
  final String name;
  final Future<void> Function(Stage stage) draw;
}

/// The glass of the pictures.
AppleThemeData theme({GlassOpticalSpec? glass}) {
  final AppleThemeData dark = AppleThemeData.dark(fontFamily: font);
  return glass == null ? dark : dark.copyWith(glass: glass);
}

Future<void> loadFonts(WidgetTester tester) => tester.runAsync(() async {
  Future<void> load(String family, String path) async {
    final Uint8List bytes = File(path).readAsBytesSync();
    await (FontLoader(
      family,
    )..addFont(Future<ByteData>.value(ByteData.sublistView(bytes)))).load();
  }

  await load(font, 'assets/fonts/Geist.ttf');
  await load(
    'MaterialIcons',
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  await GlassShaderRegistry.load();
});

/// Where a picture is drawn and shot. Its clock only moves with [wait] and [record].
class Stage {
  Stage(this.tester, this.directory);

  final WidgetTester tester;
  final Directory directory;
  final GlobalKey _screen = GlobalKey();
  final ValueNotifier<Offset?> _finger = ValueNotifier<Offset?>(null);
  final ValueNotifier<bool> _down = ValueNotifier<bool>(false);
  double _ratio = 2;
  int _shots = 0;

  /// Shows [child] on a ground of [height]. Stills are shot at twice the size, loops at once.
  Future<void> show(
    double height,
    Widget child, {
    double ratio = 2,
    AppleThemeData? look,
  }) async {
    _ratio = ratio;
    tester.view
      ..devicePixelRatio = ratio
      ..physicalSize = Size(width * ratio, height * ratio);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: Brightness.dark, fontFamily: font),
        builder: (BuildContext context, Widget? app) =>
            AppleTheme(data: look ?? theme(), child: app!),
        home: RepaintBoundary(
          key: _screen,
          child: ColoredBox(
            color: ground,
            child: DefaultTextStyle(
              style: text(16),
              child: Stack(
                children: <Widget>[
                  Positioned.fill(child: child),
                  ListenableBuilder(
                    listenable: Listenable.merge(<Listenable>[_finger, _down]),
                    builder: (BuildContext context, _) => _finger.value == null
                        ? const SizedBox()
                        : Positioned(
                            left: _finger.value!.dx - 16,
                            top: _finger.value!.dy - 16,
                            child: IgnorePointer(
                              child: FingerDot(down: _down.value),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await wait(1200);
  }

  /// Lets time pass in small steps, as springs want it.
  Future<void> wait(int milliseconds) async {
    for (int t = 0; t < milliseconds; t += 20) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  /// The pointer dot: where it is, and whether it presses.
  void finger(Offset? at, {bool down = false}) {
    _finger.value = at;
    _down.value = down;
  }

  Future<ui.Image> image() async {
    final RenderRepaintBoundary b =
        _screen.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    return (await tester.runAsync(() => b.toImage(pixelRatio: _ratio)))!;
  }

  /// Writes what is seen now as the next frame of the picture.
  Future<void> shoot() async {
    final ui.Image picture = await image();
    await tester.runAsync(() async {
      final ByteData data = (await picture.toByteData(
        format: ui.ImageByteFormat.png,
      ))!;
      File(
        '${directory.path}/${(_shots++).toString().padLeft(4, '0')}.png',
      ).writeAsBytesSync(data.buffer.asUint8List());
    });
    picture.dispose();
  }

  /// A loop of [seconds] at 25 frames a second. [at] sets the scene for the time before each.
  Future<void> record(
    double seconds,
    Future<void> Function(double time) at,
  ) async {
    const int ms = 40;
    final int frames = (seconds * 1000 / ms).round();
    for (int i = 0; i < frames; i++) {
      await at(i * ms / 1000);
      await tester.pump(const Duration(milliseconds: ms));
      await shoot();
    }
  }
}

/// 0 before [from], 1 after [to], eased in between.
double ramp(double time, double from, double to) {
  final double t = ((time - from) / (to - from)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

TextStyle text(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = ink,
  double height = 1.3,
}) => TextStyle(
  fontFamily: font,
  fontSize: size,
  fontWeight: weight,
  fontVariations: <FontVariation>[
    FontVariation.weight(weight.value.toDouble()),
  ],
  color: color,
  height: height,
  decoration: TextDecoration.none,
);

/// Text at a place. [align] says which side of it [x] is.
Widget label(
  String words,
  double x,
  double y, {
  double size = 16,
  FontWeight weight = FontWeight.w500,
  Color color = ink,
  TextAlign align = TextAlign.left,
}) {
  const double box = 760;
  return Positioned(
    left: switch (align) {
      TextAlign.center => x - box / 2,
      TextAlign.right => x - box,
      _ => x,
    },
    top: y,
    width: align == TextAlign.left ? null : box,
    child: Text(
      words,
      textAlign: align,
      style: text(size, weight: weight, color: color),
    ),
  );
}

/// A title with a quieter line below it.
List<Widget> note(
  String title,
  String below,
  double x,
  double y, {
  TextAlign align = TextAlign.left,
}) => <Widget>[
  label(title, x, y, size: 17, weight: FontWeight.w600, align: align),
  label(below, x, y + 23, size: 14, color: quiet, align: align),
];

/// Thin lines from labels to what they name, with a dot on that end.
class Leaders extends StatelessWidget {
  const Leaders(this.lines, {super.key, this.color = accent});

  /// Each a path of points; the last one gets the dot.
  final List<List<Offset>> lines;
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(child: CustomPaint(painter: _Leaders(lines, color))),
  );
}

class _Leaders extends CustomPainter {
  const _Leaders(this.lines, this.color);
  final List<List<Offset>> lines;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    for (final List<Offset> points in lines) {
      final Path path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final Offset p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas
        ..drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = color,
        )
        ..drawCircle(points.last, 3, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_Leaders old) => true;
}

/// A dashed outline.
void dashed(
  Canvas canvas,
  Path path,
  Color color, {
  double on = 5,
  double off = 5,
  double stroke = 1.2,
}) {
  final Paint paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke
    ..color = color;
  for (final ui.PathMetric m in path.computeMetrics()) {
    for (double d = 0; d < m.length; d += on + off) {
      canvas.drawPath(m.extractPath(d, math.min(d + on, m.length)), paint);
    }
  }
}

class Paint2 extends CustomPainter {
  const Paint2(this.draw);
  final void Function(Canvas canvas, Size size) draw;
  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size);
  @override
  bool shouldRepaint(Paint2 old) => true;
}

class FingerDot extends StatelessWidget {
  const FingerDot({super.key, required this.down});
  final bool down;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 32,
    child: Center(
      child: Container(
        width: down ? 24 : 30,
        height: down ? 24 : 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: down ? 0.85 : 0.35),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const <BoxShadow>[
            BoxShadow(color: Color(0x80000000), blurRadius: 8),
          ],
        ),
      ),
    ),
  );
}

/// "✓ Do" or "✗ Don't": a shape and a word, so that colour is never the only sign.
class Mark extends StatelessWidget {
  const Mark(this.right, {super.key, this.words});
  final bool right;
  final String? words;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: right ? good : bad,
        ),
        child: Icon(
          right ? Icons.check_rounded : Icons.close_rounded,
          size: 19,
          color: ground,
        ),
      ),
      const SizedBox(width: 9),
      Text(
        words ?? (right ? 'Do' : 'Don’t'),
        style: text(19, weight: FontWeight.w700),
      ),
    ],
  );
}

/// A rounded window onto a little screen.
class Screen extends StatelessWidget {
  const Screen({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.radius = 28,
  });
  final Widget child;
  final double? width, height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: faint),
    ),
    child: ClipRRect(borderRadius: BorderRadius.circular(radius), child: child),
  );
}

/// The same scene twice: right on the left, wrong on the right.
Future<void> pair(
  Stage stage, {
  required Widget doScene,
  required Widget dontScene,
  required String doWords,
  required String dontWords,
  double sceneHeight = 360,
}) => stage.show(
  sceneHeight + 104,
  Stack(
    children: <Widget>[
      for (final (int i, Widget scene) in <Widget>[doScene, dontScene].indexed)
        Positioned(
          left: 24 + i * 388,
          top: 18,
          width: 364,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Mark(i == 0),
              const SizedBox(height: 10),
              Screen(width: 364, height: sceneHeight, child: scene),
              const SizedBox(height: 10),
              Text(i == 0 ? doWords : dontWords, style: text(15, color: quiet)),
            ],
          ),
        ),
    ],
  ),
);

// ---------------------------------------------------------------- invented content

/// A dusk landscape: sky, sun, ridges, water. Enough colour and line for glass to bend.
class Landscape extends StatelessWidget {
  const Landscape({super.key, this.shift = 0, this.day = false});
  final double shift;
  final bool day;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(painter: _Landscape(shift, day), size: Size.infinite),
  );
}

class _Landscape extends CustomPainter {
  const _Landscape(this.shift, this.day);
  final double shift;
  final bool day;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, h * 0.7),
          day
              ? const <Color>[
                  Color(0xFF3E8EDB),
                  Color(0xFFA9DCF2),
                  Color(0xFFFFE9C7),
                ]
              : const <Color>[
                  Color(0xFF1B2A6B),
                  Color(0xFF8A4C9E),
                  Color(0xFFFF9A6B),
                ],
          const <double>[0, 0.6, 1],
        ),
    );
    final Offset sun = Offset(w * 0.68 + shift, h * 0.34);
    canvas.drawCircle(
      sun,
      math.min(w, h) * 0.14,
      Paint()..color = day ? const Color(0xFFFFF4CE) : const Color(0xFFFFD166),
    );
    // Thin bands of cloud.
    final Paint cloud = Paint()..color = const Color(0x55FFFFFF);
    for (int i = 0; i < 6; i++) {
      final double y = h * (0.10 + 0.065 * i);
      final double x = ((i * 197) % 100) / 100 * w;
      canvas.drawRRect(
        RRect.fromLTRBR(
          x - w * 0.16,
          y,
          x + w * 0.16,
          y + 5,
          const Radius.circular(3),
        ),
        cloud,
      );
    }
    void ridge(double base, double rise, double phase, Color color) {
      final Path p = Path()..moveTo(0, h);
      for (double x = 0; x <= w + 12; x += 12) {
        final double a = x / w * math.pi * 2;
        p.lineTo(
          x,
          h * base -
              h *
                  rise *
                  (0.6 * math.sin(a * 1.3 + phase).abs() +
                      0.4 * math.sin(a * 3.1 + phase * 2).abs()),
        );
      }
      canvas.drawPath(
        p
          ..lineTo(w, h)
          ..close(),
        Paint()..color = color,
      );
    }

    ridge(
      0.70,
      0.24,
      0.6,
      day ? const Color(0xFF4F8F8B) : const Color(0xFF5B3A7E),
    );
    ridge(
      0.76,
      0.17,
      2.2,
      day ? const Color(0xFF2F6E63) : const Color(0xFF3B2A63),
    );
    ridge(
      0.80,
      0.08,
      4.0,
      day ? const Color(0xFF1D4B42) : const Color(0xFF211C48),
    );
    canvas.drawRect(
      Rect.fromLTRB(0, h * 0.80, w, h),
      Paint()..color = day ? const Color(0xFF1F6F9A) : const Color(0xFF14204A),
    );
    final Paint glint = Paint()
      ..color = (day ? const Color(0xFFBFEAFF) : const Color(0xFFFFB37A))
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (double y = h * 0.825; y < h; y += 13) {
      final double half = 18 + (y - h * 0.8) * 0.5;
      for (int k = -1; k <= 1; k++) {
        final double x = sun.dx + k * half * 2.4 + (y * 7 % 23) - 11;
        canvas.drawLine(
          Offset(x - half * (k == 0 ? 1 : 0.4), y),
          Offset(x + half * (k == 0 ? 1 : 0.4), y),
          glint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Landscape old) => old.shift != shift || old.day != day;
}

const List<Color> hues = <Color>[
  Color(0xFFFF7A59),
  Color(0xFF34C7A5),
  Color(0xFF5B8CFF),
  Color(0xFFFFC247),
  Color(0xFFC06BFF),
  Color(0xFFFF5C8A),
];

const List<(String, String)> places = <(String, String)>[
  ('Harbour walk', '2.4 km, mostly flat'),
  ('Pine ridge', '6.1 km, steep start'),
  ('Old orchard', '3.0 km, shaded'),
  ('River steps', '4.5 km, by the water'),
  ('Lantern lane', '1.8 km, evenings'),
  ('North meadow', '5.2 km, open sky'),
  ('Cliff garden', '2.9 km, windy'),
  ('Mill pond', '3.7 km, quiet'),
];

/// A small picture for a row or a tile.
class Tile extends StatelessWidget {
  const Tile(this.index, {super.key, this.size = 48, this.radius = 12});
  final int index;
  final double size, radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: Paint2((Canvas canvas, Size s) {
          final Color c = hues[index % hues.length];
          canvas
            ..drawColor(c, BlendMode.src)
            ..drawCircle(
              Offset(s.width * 0.68, s.height * 0.3),
              s.width * 0.16,
              Paint()..color = const Color(0xCCFFFFFF),
            )
            ..drawPath(
              Path()
                ..moveTo(0, s.height)
                ..lineTo(s.width * 0.36, s.height * 0.44)
                ..lineTo(s.width * 0.6, s.height * 0.74)
                ..lineTo(s.width * 0.76, s.height * 0.58)
                ..lineTo(s.width, s.height * 0.9)
                ..lineTo(s.width, s.height)
                ..close(),
              Paint()..color = Color.lerp(c, const Color(0xFF101828), 0.55)!,
            );
        }),
      ),
    ),
  );
}

/// One row of the list of walks, plain.
class Walk extends StatelessWidget {
  const Walk(this.index, {super.key, this.color = ink});
  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final (String name, String about) = places[index % places.length];
    return SizedBox(
      height: 64,
      child: Row(
        children: <Widget>[
          Tile(index),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  maxLines: 1,
                  style: text(16, weight: FontWeight.w600, color: color),
                ),
                Text(
                  about,
                  maxLines: 1,
                  style: text(13, color: color.withValues(alpha: 0.68)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The list of walks as a screen's content, [scroll] pixels down.
class Walks extends StatelessWidget {
  const Walks({
    super.key,
    this.scroll = 0,
    this.top = 64,
    this.title = 'Walks',
  });
  final double scroll, top;
  final String title;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: panel,
    child: ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        maxHeight: double.infinity,
        child: Transform.translate(
          offset: Offset(0, -scroll),
          child: Padding(
            padding: EdgeInsets.fromLTRB(18, top, 18, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (title.isNotEmpty) ...<Widget>[
                  Text(title, style: text(28, weight: FontWeight.w700)),
                  const SizedBox(height: 8),
                ],
                for (int i = 0; i < 12; i++) Walk(i),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
