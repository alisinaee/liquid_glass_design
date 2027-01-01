/// Abstract pictures drawn by code, the ones the photos app shows.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

// Ground and three colours. Dark and light ones take turns in bands of rows, so that the
// toolbar has something to adapt to.
const List<List<Color>> _dark = <List<Color>>[
  <Color>[
    Color(0xFF14213D),
    Color(0xFFFCA311),
    Color(0xFFE5383B),
    Color(0xFF3A86FF),
  ],
  <Color>[
    Color(0xFF0B3D2E),
    Color(0xFF2EC4B6),
    Color(0xFFCBF3F0),
    Color(0xFFFF9F1C),
  ],
  <Color>[
    Color(0xFF2D0A31),
    Color(0xFFF72585),
    Color(0xFF7209B7),
    Color(0xFF4CC9F0),
  ],
  <Color>[
    Color(0xFF1F1B18),
    Color(0xFFD9534F),
    Color(0xFFE8A87C),
    Color(0xFF41B3A3),
  ],
];
const List<List<Color>> _light = <List<Color>>[
  <Color>[
    Color(0xFFF4F1DE),
    Color(0xFFE07A5F),
    Color(0xFF81B29A),
    Color(0xFFF2CC8F),
  ],
  <Color>[
    Color(0xFFDFF3FF),
    Color(0xFF3A86FF),
    Color(0xFFFFBE0B),
    Color(0xFFFFFFFF),
  ],
  <Color>[
    Color(0xFFFFE5EC),
    Color(0xFFFF5D8F),
    Color(0xFFFFB3C6),
    Color(0xFF6A4C93),
  ],
  <Color>[
    Color(0xFFEDF6E5),
    Color(0xFF6BBF59),
    Color(0xFFF9C74F),
    Color(0xFF277DA1),
  ],
];

const List<String> _names = <String>[
  'Low sun',
  'Soft hills',
  'Rings',
  'Blocks',
  'Beads',
  'Ribbons',
];

/// How many pictures there are.
const int pictureCount = 48;

bool _isLight(int i) => (i ~/ 9).isOdd;

List<Color> _colours(int i) =>
    (_isLight(i) ? _light : _dark)[(i * 7 + i ~/ 6) % 4];

int _style(int i) => (i * 5 + i ~/ 6) % 6;

/// What picture [i] is called.
String pictureName(int i) => '${_names[_style(i)]} ${i + 1}';

/// About how bright picture [i] is, from 0 to 1.
double pictureLight(int i) => _isLight(i) ? 0.75 : 0.18;

/// Draws picture [i] into [size].
void paintPicture(Canvas canvas, Size size, int i) {
  final math.Random r = math.Random(i * 31 + 7);
  final List<Color> c = _colours(i);
  final double w = size.width;
  final double h = size.height;
  canvas
    ..save()
    ..clipRect(Offset.zero & size)
    ..drawRect(Offset.zero & size, Paint()..color = c[0]);
  final Paint p = Paint();
  switch (_style(i)) {
    case 0:
      final Offset sun = Offset(
        w * (0.3 + r.nextDouble() * 0.4),
        h * (0.3 + r.nextDouble() * 0.25),
      );
      canvas.drawCircle(sun, w * 0.26, p..color = c[1]);
      for (int k = 0; k < 5; k++) {
        final double y = h * (0.56 + k * 0.09);
        canvas.drawRect(
          Rect.fromLTWH(0, y, w, h * 0.04),
          p..color = c[2 + k % 2],
        );
      }
    case 1:
      for (int k = 0; k < 3; k++) {
        final double y = h * (0.42 + k * 0.18);
        canvas.drawPath(
          Path()
            ..moveTo(0, h)
            ..lineTo(0, y + r.nextDouble() * h * 0.2)
            ..cubicTo(
              w * 0.3,
              y - h * (0.1 + r.nextDouble() * 0.2),
              w * 0.65,
              y + h * 0.2,
              w,
              y - r.nextDouble() * h * 0.15,
            )
            ..lineTo(w, h)
            ..close(),
          p..color = c[k + 1],
        );
      }
    case 2:
      final Offset mid = Offset(
        w * (0.2 + r.nextDouble() * 0.6),
        h * (0.2 + r.nextDouble() * 0.6),
      );
      for (int k = 9; k >= 1; k--) {
        canvas.drawCircle(
          mid,
          w * 0.095 * k,
          p..color = k.isEven ? c[0] : c[1 + k % 3],
        );
      }
    case 3:
      double x = 0;
      int n = 0;
      while (x < w) {
        final double width = w * (0.18 + r.nextDouble() * 0.28);
        double y = 0;
        while (y < h) {
          final double height = h * (0.18 + r.nextDouble() * 0.4);
          canvas.drawRect(
            Rect.fromLTWH(x, y, width, height).deflate(w * 0.012),
            p..color = c[(n++ * 3 + r.nextInt(2)) % 4],
          );
          y += height;
        }
        x += width;
      }
    case 4:
      for (int y = 0; y < 5; y++) {
        for (int x = 0; x < 5; x++) {
          canvas.drawCircle(
            Offset(w * (x + 0.5) / 5, h * (y + 0.5) / 5),
            w * (0.035 + r.nextDouble() * 0.06),
            p..color = c[1 + r.nextInt(3)],
          );
        }
      }
    default:
      final double tilt = r.nextDouble() * 0.5 - 0.25;
      for (int k = 0; k < 4; k++) {
        final double y = h * (0.15 + k * 0.24);
        canvas.drawPath(
          Path()
            ..moveTo(-w * 0.1, y - h * tilt)
            ..cubicTo(
              w * 0.35,
              y - h * 0.25,
              w * 0.65,
              y + h * 0.25,
              w * 1.1,
              y + h * tilt,
            ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = h * (0.05 + r.nextDouble() * 0.08)
            ..color = c[1 + k % 3],
        );
      }
  }
  canvas.restore();
}

final Map<int, ui.Image> _thumbs = <int, ui.Image>{};

/// A small picture of picture [i], made once: the grid only moves them.
ui.Image thumbnail(int i) => _thumbs.putIfAbsent(i, () {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  paintPicture(Canvas(recorder), const Size(260, 260), i);
  final ui.Picture picture = recorder.endRecording();
  final ui.Image image = picture.toImageSync(260, 260);
  picture.dispose();
  return image;
});

/// Picture [index] at any size.
class PicturePainter extends CustomPainter {
  const PicturePainter(this.index);

  final int index;

  @override
  void paint(Canvas canvas, Size size) => paintPicture(canvas, size, index);

  @override
  bool shouldRepaint(PicturePainter old) => old.index != index;
}
