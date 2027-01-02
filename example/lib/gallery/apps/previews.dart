/// The living pictures of the app cards. Only one of them moves at a time.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart' hide Type;
import 'art.dart';
import 'city.dart';
import 'pictures.dart';
import 'studio/film.dart';
import 'studio/look.dart';

/// Gives [builder] a time that runs while [moving] and on the screen.
class Living extends StatefulWidget {
  const Living({super.key, required this.moving, required this.builder});

  final bool moving;
  final Widget Function(BuildContext context, ValueListenable<double> time)
  builder;

  @override
  State<Living> createState() => _LivingState();
}

class _LivingState extends State<Living> with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(3);
  late final Ticker _ticker = createTicker((Duration now) {
    _time.value += ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = now;
  });
  Duration _last = Duration.zero;
  ScrollPosition? _scroll;

  void _run() {
    if (!mounted) return;
    final RenderObject? box = context.findRenderObject();
    bool seen = false;
    if (box is RenderBox && box.attached && box.hasSize) {
      seen = MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      ).overlaps(Offset.zero & MediaQuery.sizeOf(context));
    }
    final bool run = widget.moving && seen && !Motion.calm(context);
    if (run && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!run) {
      _ticker.stop();
    }
  }

  void _soon() => WidgetsBinding.instance.addPostFrameCallback((_) => _run());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ScrollPosition? scroll = Scrollable.maybeOf(
      context,
      axis: Axis.vertical,
    )?.position;
    if (scroll != _scroll) {
      _scroll?.removeListener(_run);
      _scroll = scroll?..addListener(_run);
    }
    _soon();
  }

  @override
  void didUpdateWidget(Living old) {
    super.didUpdateWidget(old);
    _soon();
  }

  @override
  void dispose() {
    _scroll?.removeListener(_run);
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _time);
}

/// The ground of the music card.
class MusicPreview extends CustomPainter {
  MusicPreview(this.time) : super(repaint: time);

  final ValueListenable<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    AlbumPainter(albums.first, phase: time).paint(canvas, size);
    // The line of a title that plays.
    final double y = size.height * 0.56;
    final Paint line = Paint()
      ..color = const Color(0xFFF5F5F7)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 18; i++) {
      final double x = size.width * (i + 0.5) / 18;
      final double h = 4 + 14 * math.sin(time.value * 3 + i * 1.3).abs();
      canvas.drawLine(Offset(x, y - h / 2), Offset(x, y + h / 2), line);
    }
  }

  @override
  bool shouldRepaint(MusicPreview old) => false;
}

/// The ground of the maps card: the city passing by.
class CityPreview extends CustomPainter {
  CityPreview(this.time) : super(repaint: time);

  final ValueListenable<double> time;

  @override
  void paint(Canvas canvas, Size size) => CityPainter(
    camera: ValueNotifier<Camera>(
      Camera(
        crossing(home.$1, home.$2) +
            Offset(math.sin(time.value * 0.3) * 90, time.value * 6 % 120),
        0.9,
      ),
    ),
    style: MapStyle.night,
    route: routeTo(places.first),
    labels: false,
  ).paint(canvas, size);

  @override
  bool shouldRepaint(CityPreview old) => false;
}

/// The ground of the photos card: pictures that drift up.
class PhotosPreview extends CustomPainter {
  PhotosPreview(this.time) : super(repaint: time);

  final ValueListenable<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final double cell = (size.width - 2) / 2;
    final double step = cell + 2;
    final double moved = time.value * 12;
    final int first = (moved / step).floor();
    final Paint paint = Paint()..filterQuality = FilterQuality.medium;
    for (int row = 0; row * step - moved % step < size.height; row++) {
      for (int x = 0; x < 2; x++) {
        final ui.Image image = thumbnail(
          ((first + row) * 2 + x) % pictureCount,
        );
        canvas.drawImageRect(
          image,
          Rect.fromLTWH(0, 0, image.width * 1.0, image.height * 1.0),
          Rect.fromLTWH(x * step, row * step - moved % step, cell, cell),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PhotosPreview old) => false;
}

// The set of the Studio card at second [t]: its tubes on, the lamps going round, and three
// pieces of glass on the side that has room.
Scene _studioAt(double t, Size size) {
  final bool broad = size.width > size.height * 1.15;
  final Stage stage = Stage(
    size,
    unit: math.min(size.width / (broad ? 660 : 400), size.height / 470),
    middle: Offset(size.width * (broad ? 0.66 : 0.5), size.height * 0.4),
  );
  final double u = stage.unit;
  Shape piece(double x, double y, double w, double h, double r, double n) =>
      Shape(
        Rect.fromCenter(
          center: stage.toScreen(Offset(x, y)),
          width: w * u,
          height: h * u,
        ),
        r * u,
        n,
      );
  return Scene(stage)
    ..time = t
    ..neon = <double>[1, 1, 1]
    ..art = 0.6
    ..focus = 3
    ..softX = -190 + math.sin(t * 0.22) * 24
    ..soft = 0.35
    ..edge = 1
    ..letterbox = 0
    ..rail = broad ? 0.8 : 0
    ..spacing = 24 * u
    ..lampAngle = <double>[
      -52 + t * 7,
      104 + math.sin(t * 0.3) * 30,
      160 + t * 5,
    ]
    ..lampPower = <double>[1, 0.7, 0.9]
    ..shapes = <Shape>[
      piece(-40, -10, 196, 250, 54, 4.5),
      piece(
        92 + math.cos(t * 0.5) * 34,
        -34 + math.sin(t * 0.5) * 70,
        126,
        126,
        63,
        2,
      ),
      piece(14, 150 + math.sin(t * 0.37) * 10, 220, 62, 31, 2),
    ];
}

/// The ground of the Studio card.
class StudioPreview extends CustomPainter {
  StudioPreview(this.time) : super(repaint: time) {
    StudioAssets.load();
  }

  final ValueListenable<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    SetPainter(_studioAt(time.value, size), time).paint(canvas, size);
  }

  @override
  bool shouldRepaint(StudioPreview old) => false;
}

/// The glass of the Studio card, with the light on its edges and the lamps.
class StudioShapes extends StatelessWidget {
  const StudioShapes(this.time, {super.key});

  final ValueListenable<double> time;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints room) {
      final Size size = room.biggest;
      final double unit = _studioAt(0, size).stage.unit;
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          GlassMerge(
            spacing: (24 * unit).roundToDouble(),
            spec: AppleTheme.of(context).glass.copyWith(
              blurSigma: 3,
              rimBlurSigma: 0.6,
              edgeWidth: 48,
              edgeBend: 96,
              prism: 0.55,
              tint: -0.06,
              rimStrength: 1.1,
              shadowOpacity: 0.3,
              shadowSize: 50,
              shadowOffsetY: 22,
            ),
            child: ValueListenableBuilder<double>(
              valueListenable: time,
              builder: (BuildContext context, double t, _) => Stack(
                children: <Widget>[
                  for (final (int i, Shape s) in _studioAt(
                    t,
                    size,
                  ).shapes.indexed)
                    Positioned.fromRect(
                      rect: s.rect,
                      child: GlassSurface(
                        glassId: i,
                        glassTransition: GlassTransition.identity,
                        borderRadius: i == 0 ? s.radius : 999,
                        cornerExponent: i == 0 ? s.exponent : 2,
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
            ),
          ),
          CustomPaint(painter: _StudioLight(time)),
        ],
      );
    },
  );
}

class _StudioLight extends CustomPainter {
  _StudioLight(this.time) : super(repaint: time);

  final ValueListenable<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Scene scene = _studioAt(time.value, size);
    EdgeLightPainter(scene, time).paint(canvas, size);
    LampPainter(scene, time, grain: false).paint(canvas, size);
  }

  @override
  bool shouldRepaint(_StudioLight old) => false;
}

/// A toolbar and an event of real glass over the week, for the featured card of the calendar.
class CalendarGlass extends StatelessWidget {
  const CalendarGlass(this.time, {super.key});

  final ValueListenable<double> time;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints room) {
      final double w = room.maxWidth, h = room.maxHeight;
      const TextStyle said = TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );
      return Stack(
        children: <Widget>[
          Positioned(
            right: 16,
            top: 16,
            child: GlassSurface(
              borderRadius: 999,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: const Text('Day   Week   Month', style: said),
            ),
          ),
          ValueListenableBuilder<double>(
            valueListenable: time,
            builder: (BuildContext context, double t, Widget? event) =>
                Positioned(
                  left: w * 0.52 + math.sin(t * 0.35) * w * 0.06 - 40,
                  top: h * 0.3 + math.sin(t * 0.55) * h * 0.12,
                  child: event!,
                ),
            child: const GlassSurface(
              borderRadius: 22,
              tint: Color(0x4D0A84FF),
              padding: EdgeInsets.fromLTRB(18, 14, 26, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Design review', style: said),
                  Text(
                    '13:00 to 14:00',
                    style: TextStyle(
                      color: Color(0xCCFFFFFF),
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// Drops of real glass that meet and part, for the featured card of Liquid.
class LiquidDrops extends StatelessWidget {
  const LiquidDrops(this.time, {super.key});

  final ValueListenable<double> time;

  // Place as a share of the card, size, how far it swings and how fast.
  static const List<(double, double, double, double, double)> _drops =
      <(double, double, double, double, double)>[
        (0.70, 0.36, 132, 14, 0.5),
        (0.82, 0.42, 82, 58, 0.8),
        (0.58, 0.27, 66, 46, -0.65),
        (0.88, 0.18, 52, 22, 0.9),
        (0.52, 0.48, 46, 30, 0.75),
      ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints room) {
      final double w = room.maxWidth, h = room.maxHeight;
      final double k = (w / 900).clamp(0.6, 1.1);
      return GlassMerge(
        spacing: 24,
        spec: AppleTheme.of(context).glass.copyWith(
          blurSigma: 2,
          rimBlurSigma: 0.5,
          edgeWidth: 52,
          edgeBend: 104,
          prism: 0.6,
          tint: -0.06,
          rimStrength: 1.35,
          shadowOpacity: 0.3,
          shadowSize: 50,
          shadowOffsetY: 22,
        ),
        child: ValueListenableBuilder<double>(
          valueListenable: time,
          builder: (BuildContext context, double t, _) => Stack(
            children: <Widget>[
              for (final (
                    int i,
                    (double x, double y, double d, double far, double speed),
                  )
                  in _drops.indexed)
                Positioned(
                  left: w * x - d * k / 2 + math.cos(t * speed + i) * far * k,
                  top:
                      h * y -
                      d * k / 2 +
                      math.sin(t * speed * 1.3 + i) * far * k * 0.7,
                  child: GlassSurface(
                    glassId: i,
                    borderRadius: d,
                    cornerExponent: 2,
                    child: SizedBox.square(dimension: d * k),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
