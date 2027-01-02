/// What lies behind the liquid: a vivid poster that drifts slowly, with crisp edges that show
/// how the glass bends them.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../design/tokens.dart';

class LiquidBackground extends CustomPainter {
  LiquidBackground(this.time, {this.word = 'LIQUID', this.pixelRatio = 1})
    : super(repaint: time);

  final ValueListenable<double> time;
  final String word;

  /// Device pixels per logical pixel, for the picture of the outlined word.
  final double pixelRatio;

  TextPainter? _solid;
  ui.Image? _hollow;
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

  // The word in outline. A variable font draws its letters from parts that overlap, and a
  // stroke shows every one of them: the fill takes away what lies inside the letters.
  ui.Image _outline(double size) {
    final TextPainter line = _word(
      size,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 4
        ..color = const Color(0x99F7F2FF),
      const Color(0x00000000),
    );
    final TextPainter inside = _word(size, null, const Color(0xFF000000));
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder)
      ..scale(pixelRatio)
      ..translate(_edge, _edge)
      ..saveLayer(null, Paint());
    line.paint(canvas, Offset.zero);
    canvas.saveLayer(null, Paint()..blendMode = BlendMode.dstOut);
    inside.paint(canvas, Offset.zero);
    canvas
      ..restore()
      ..restore();
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(
      ((line.width + 2 * _edge) * pixelRatio).ceil(),
      ((line.height + 2 * _edge) * pixelRatio).ceil(),
    );
    picture.dispose();
    line.dispose();
    inside.dispose();
    return image;
  }

  // Room for the outline around the box of the word.
  static const double _edge = 8;

  /// Frees what it keeps between frames.
  void dispose() {
    _solid?.dispose();
    _hollow?.dispose();
    _solid = null;
    _hollow = null;
  }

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
      dispose();
      _for = big;
      _solid = _word(big, null, const Color(0xE6F7F2FF));
      _hollow = _outline(big);
    }
    final double span = _solid!.width + big * 0.4;
    final Paint smooth = Paint()..filterQuality = FilterQuality.low;
    for (final (bool solid, double y, double speed) in <(bool, double, double)>[
      (true, h * 0.34, -9),
      (false, h * 0.34 + big * 1.02, 11),
      (false, h * 0.34 - big * 1.02, 7),
    ]) {
      double x = (t * speed) % span - span;
      while (x < w) {
        if (solid) {
          _solid!.paint(canvas, Offset(x, y));
        } else {
          final ui.Image image = _hollow!;
          canvas.drawImageRect(
            image,
            Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
            Offset(x - _edge, y - _edge) &
                Size(image.width / pixelRatio, image.height / pixelRatio),
            smooth,
          );
        }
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
      old.time != time || old.word != word || old.pixelRatio != pixelRatio;
}
