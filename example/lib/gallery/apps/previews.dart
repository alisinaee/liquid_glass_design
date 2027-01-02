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
