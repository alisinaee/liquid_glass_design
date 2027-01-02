import 'package:flutter/widgets.dart';

/// The few symbols the package draws itself, so that it needs no icon font.
enum GlassGlyphShape {
  /// Magnifying glass.
  search,

  /// Cross.
  close,

  /// Plus sign.
  plus,

  /// Minus sign.
  minus,

  /// Chevron pointing towards the end of the line.
  chevron,

  /// Check mark, never mirrored.
  check,
}

/// Draws a [GlassGlyphShape] with the ambient [IconTheme]. Internal.
class GlassGlyph extends StatelessWidget {
  /// Creates a [GlassGlyph].
  const GlassGlyph(this.shape, {super.key, this.size, this.color});

  /// Which symbol.
  final GlassGlyphShape shape;

  /// Edge length.
  final double? size;

  /// Stroke colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final IconThemeData icons = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(size ?? icons.size ?? 18.0),
      painter: _GlyphPainter(
        shape,
        color ?? icons.color ?? const Color(0xFF808080),
        Directionality.of(context) == TextDirection.rtl,
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.shape, this.color, this.mirrored);

  final GlassGlyphShape shape;
  final Color color;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide;
    final Paint pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset at(double x, double y) => Offset((mirrored ? 1 - x : x) * s, y * s);
    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(at(x1, y1), at(x2, y2), pen);

    switch (shape) {
      case GlassGlyphShape.search:
        canvas.drawCircle(at(0.43, 0.43), s * 0.29, pen);
        line(0.65, 0.65, 0.86, 0.86);
      case GlassGlyphShape.close:
        line(0.25, 0.25, 0.75, 0.75);
        line(0.75, 0.25, 0.25, 0.75);
      case GlassGlyphShape.plus:
        line(0.5, 0.18, 0.5, 0.82);
        line(0.18, 0.5, 0.82, 0.5);
      case GlassGlyphShape.minus:
        line(0.18, 0.5, 0.82, 0.5);
      case GlassGlyphShape.chevron:
        line(0.38, 0.22, 0.66, 0.5);
        line(0.66, 0.5, 0.38, 0.78);
      case GlassGlyphShape.check:
        canvas
          ..drawLine(Offset(s * 0.18, s * 0.54), Offset(s * 0.4, s * 0.76), pen)
          ..drawLine(Offset(s * 0.4, s * 0.76), Offset(s * 0.82, s * 0.26), pen);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.shape != shape || old.color != color || old.mirrored != mirrored;
}
