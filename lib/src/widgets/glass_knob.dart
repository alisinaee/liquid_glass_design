import 'package:flutter/widgets.dart';

/// The knob of a switch or a slider: white at rest, and glass while it is touched.
///
/// It is painted, not a `GlassSurface`: what it has to bend is the track right
/// under it, which the glass on the web cannot see. So it draws the track again,
/// magnified, as a lens would show it.
class GlassKnob extends StatelessWidget {
  /// Creates a [GlassKnob].
  const GlassKnob({
    super.key,
    required this.size,
    required this.touched,
    required this.before,
    required this.after,
    required this.band,
    this.grow = 1.35,
    this.reduceMotion = false,
  });

  /// Size at rest.
  final double size;

  /// Whether it is held.
  final bool touched;

  /// Colour of the track on the left of the knob's middle.
  final Color before;

  /// Colour of the track on the right of it.
  final Color after;

  /// Height of the magnified track, as a share of the knob's height.
  final double band;

  /// How much it swells while held.
  final double grow;

  /// Whether it changes at once.
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    // Ticks only while it changes; at rest there is no ticker.
    tween: Tween<double>(end: touched ? 1.0 : 0.0),
    duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 160),
    curve: Curves.easeOutCubic,
    builder: (BuildContext context, double t, _) =>
        CustomPaint(size: Size.square(size), painter: _KnobPainter(t, before, after, band, grow)),
  );
}

class _KnobPainter extends CustomPainter {
  const _KnobPainter(this.t, this.before, this.after, this.band, this.grow);

  final double t;
  final Color before;
  final Color after;
  final double band;
  final double grow;

  @override
  void paint(Canvas canvas, Size size) {
    // It swells around its middle, wider than tall.
    final Rect rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width * (1 + (grow - 1) * t * 1.35),
      height: size.height * (1 + (grow - 1) * t),
    );
    final RRect knob = RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2));
    canvas.drawRRect(
      knob.shift(const Offset(0, 2)),
      Paint()
        ..color = const Color.fromRGBO(0, 0, 0, 0.24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 5),
    );
    if (t > 0) {
      // The track seen through the lens: thicker, and rounded off at the rim.
      final double height = rect.height * band;
      canvas
        ..save()
        ..clipRRect(knob);
      void half(double from, double to, Color color) => canvas.drawRect(
        Rect.fromLTRB(from, rect.center.dy - height / 2, to, rect.center.dy + height / 2),
        Paint()..color = color.withValues(alpha: color.a * t),
      );
      half(rect.left + 2, rect.center.dx, before);
      half(rect.center.dx, rect.right - 2, after);
      canvas.restore();
    }
    canvas.drawRRect(knob, Paint()..color = Color.fromRGBO(255, 255, 255, 1 - 0.86 * t));
    if (t == 0) return;
    // Colours part at the edge, and the edge catches the light.
    void rim(Offset shift, Color color, double width) => canvas.drawRRect(
      knob.deflate(width / 2).shift(shift),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color.withValues(alpha: color.a * t),
    );
    rim(const Offset(-0.9, 0), const Color(0x9900E5FF), 1.2);
    rim(const Offset(0.9, 0), const Color(0x99FF3DBB), 1.2);
    canvas.drawRRect(
      knob.deflate(0.9),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.fromRGBO(255, 255, 255, t),
            Color.fromRGBO(255, 255, 255, 0.3 * t),
            Color.fromRGBO(255, 255, 255, 0.95 * t),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.t != t ||
      old.before != before ||
      old.after != after ||
      old.band != band ||
      old.grow != grow;
}
