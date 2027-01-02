import 'package:flutter/widgets.dart';

/// Symbols of the pickers and fields that `GlassGlyph` does not have. Internal.
enum GlassMarkShape {
  /// Check mark.
  check,

  /// Two chevrons, up and down.
  upDown,

  /// An eye.
  eye,

  /// A struck out eye.
  eyeOff,
}

/// Draws a [GlassMarkShape] with the ambient [IconTheme]. Internal.
class GlassMark extends StatelessWidget {
  /// Creates a [GlassMark].
  const GlassMark(this.shape, {super.key, this.size, this.color});

  /// Which symbol.
  final GlassMarkShape shape;

  /// Edge length.
  final double? size;

  /// Stroke colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final IconThemeData icons = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(size ?? icons.size ?? 18.0),
      painter: _MarkPainter(shape, color ?? icons.color ?? const Color(0xFF808080)),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.shape, this.color);

  final GlassMarkShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide;
    final Paint pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Path path(List<double> p) {
      final Path out = Path()..moveTo(p[0] * s, p[1] * s);
      for (int i = 2; i < p.length; i += 2) {
        out.lineTo(p[i] * s, p[i + 1] * s);
      }
      return out;
    }

    switch (shape) {
      case GlassMarkShape.check:
        canvas.drawPath(path(<double>[0.16, 0.54, 0.4, 0.76, 0.84, 0.26]), pen);
      case GlassMarkShape.upDown:
        canvas
          ..drawPath(path(<double>[0.28, 0.36, 0.5, 0.14, 0.72, 0.36]), pen)
          ..drawPath(path(<double>[0.28, 0.64, 0.5, 0.86, 0.72, 0.64]), pen);
      case GlassMarkShape.eye || GlassMarkShape.eyeOff:
        final Path eye = Path()
          ..moveTo(0.06 * s, 0.5 * s)
          ..quadraticBezierTo(0.5 * s, 0.04 * s, 0.94 * s, 0.5 * s)
          ..quadraticBezierTo(0.5 * s, 0.96 * s, 0.06 * s, 0.5 * s);
        canvas
          ..drawPath(eye, pen)
          ..drawCircle(Offset(0.5 * s, 0.5 * s), 0.13 * s, pen);
        if (shape == GlassMarkShape.eyeOff) {
          canvas.drawPath(path(<double>[0.16, 0.86, 0.84, 0.14]), pen);
        }
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.shape != shape || old.color != color;
}
