/// What lies behind the liquid: a vivid poster that drifts slowly, with crisp edges that show
/// how the glass bends them.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../design/tokens.dart';

class LiquidBackground extends CustomPainter {
  LiquidBackground(this.time, {this.word = 'LIQUID'}) : super(repaint: time);

  final ValueListenable<double> time;
  final String word;

  TextPainter? _solid, _hollow;
  double _for = 0;

  final Paint _fill = Paint();
  final Paint _line = Paint()..style = PaintingStyle.stroke;

  TextPainter _word(double size, Paint? stroke, Color color) => TextPainter(
    text: TextSpan(
      text: word,
      style: TextStyle(
        fontFamily: textFamily,
        fontSize: size,
        height: 1,
        letterSpacing: -size * 0.04,
        fontWeight: FontWeight.w900,
        fontVariations: const <FontVariation>[FontVariation('wght', 900)],
        color: stroke == null ? color : null,
        foreground: stroke,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  void _disc(Canvas canvas, Offset at, double r, Color a, Color b) {
    final Rect box = Rect.fromCircle(center: at, radius: r);
    canvas.drawCircle(
      at,
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[a, b],
        ).createShader(box),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double t = time.value;
    final double w = size.width, h = size.height;
    final double u = math.max(w, h) / 10;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    // Opaque: the alpha of the colour also fades a shader.
    _fill.color = const Color(0xFF000000);
    _fill.shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[Color(0xFF141046), Color(0xFF35125C), Color(0xFF07304A)],
    ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, _fill);
    _fill.shader = null;

    Offset at(double x, double y, double speed, double phase) => Offset(
      w * x + math.sin(t * speed + phase) * u * 0.35,
      h * y + math.cos(t * speed * 0.8 + phase) * u * 0.3,
    );

    final double m = math.min(w, h);
    _disc(
      canvas,
      at(0.86, 0.17, 0.19, 0),
      m * 0.27,
      const Color(0xFFFFC23D),
      const Color(0xFFFF4F6D),
    );
    _disc(
      canvas,
      at(0.08, 0.68, 0.15, 2),
      m * 0.34,
      const Color(0xFF29D3F0),
      const Color(0xFF3B46E0),
    );

    // Diagonal bands.
    canvas
      ..save()
      ..translate(w / 2, h * 0.52)
      ..rotate(-0.42);
    const List<Color> bands = <Color>[
      Color(0xFFFF4F81),
      Color(0xFFFF8A3D),
      Color(0xFFFFD23F),
    ];
    final double thick = m * 0.035;
    final double shift = math.sin(t * 0.13) * u * 0.4;
    for (int i = 0; i < bands.length; i++) {
      _fill.color = bands[i];
      canvas.drawRect(
        Rect.fromLTWH(-w - h, shift + i * thick * 1.7, 2 * (w + h), thick),
        _fill,
      );
    }
    canvas.restore();

    _disc(
      canvas,
      at(0.76, 0.84, 0.23, 4),
      m * 0.16,
      const Color(0xFFB5F23D),
      const Color(0xFF0FA57A),
    );

    // Rings.
    _line
      ..color = const Color(0xB3F4F1FF)
      ..strokeWidth = 2;
    final Offset rings = at(0.2, 0.2, 0.17, 1);
    for (int i = 0; i < 4; i++) {
      canvas.drawCircle(rings, m * (0.05 + i * 0.035), _line);
    }

    // Large type in two rows that pass each other.
    final double big = math.min(w * 0.34, h * 0.2);
    if (_for != big || _solid == null) {
      _for = big;
      _solid = _word(big, null, const Color(0xE6F7F2FF));
      _hollow = _word(
        big,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0x99F7F2FF),
        const Color(0x00000000),
      );
    }
    final double span = _solid!.width + big * 0.4;
    for (final (TextPainter text, double y, double speed)
        in <(TextPainter, double, double)>[
          (_solid!, h * 0.34, -9),
          (_hollow!, h * 0.34 + big * 1.02, 11),
          (_hollow!, h * 0.34 - big * 1.02, 7),
        ]) {
      double x = (t * speed) % span - span;
      while (x < w) {
        text.paint(canvas, Offset(x, y));
        x += span;
      }
    }

    // Small beads, which make the bending easy to see.
    _fill.color = const Color(0x80FFFFFF);
    const double step = 34;
    for (double y = h * 0.06; y < h * 0.24; y += step) {
      for (double x = w * 0.46; x < w * 0.72; x += step) {
        canvas.drawCircle(Offset(x, y), 2.4, _fill);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(LiquidBackground old) =>
      old.time != time || old.word != word;
}
