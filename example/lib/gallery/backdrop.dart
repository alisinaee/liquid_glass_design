import 'dart:math' as math;

import 'package:flutter/material.dart';

/// What the glass of the gallery looks at: layered dunes with crisp contour lines, so that
/// every edge of glass has something to bend. Drawn in code; it does not move.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _BackdropPainter(
        Theme.of(context).brightness == Brightness.dark,
      ),
      size: Size.infinite,
    ),
  );
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter(this.dark);

  final bool dark;

  // Mid tones by night, so that white text on glass over them keeps its contrast; pale by day.
  static const List<Color> _night = <Color>[
    Color(0xFF223A99),
    Color(0xFF6B34A8),
    Color(0xFFB23C78),
    Color(0xFFA84C30),
    Color(0xFF7F5F10),
    Color(0xFF11806F),
    Color(0xFF1767A8),
  ];
  static const List<Color> _day = <Color>[
    Color(0xFFA9C8FF),
    Color(0xFFD3B8FF),
    Color(0xFFFFB6D2),
    Color(0xFFFFC3A0),
    Color(0xFFFFE08A),
    Color(0xFFA6EBD5),
    Color(0xFFA5E0FA),
  ];

  static const double _step = 96;

  @override
  void paint(Canvas canvas, Size size) {
    final List<Color> colors = dark ? _night : _day;
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.last);
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final Color ink = dark ? const Color(0xFFFFFFFF) : const Color(0xFF29206B);
    // Each dune covers the foot of the one above it, which gives a crisp edge.
    for (int k = -1; k * _step < size.height + _step; k++) {
      Path ridge(double drop, double drift) {
        final Path path = Path();
        for (double x = -8; x <= size.width + 16; x += 8) {
          final double y =
              k * _step +
              drop +
              34 * math.sin(x / 118 + k * 1.9 + drift) +
              17 * math.sin(x / 47 - k * 0.8 + drift * 2.2);
          x == -8 ? path.moveTo(x, y) : path.lineTo(x, y);
        }
        return path;
      }

      final Color color = colors[(k + colors.length) % colors.length];
      final Path land = ridge(0, 0)
        ..lineTo(size.width + 16, size.height + _step * 3)
        ..lineTo(-8, size.height + _step * 3)
        ..close();
      canvas.drawPath(land, Paint()..color = color);
      canvas.drawPath(
        ridge(0, 0),
        line
          ..strokeWidth = 2.4
          ..color = const Color(
            0xFFFFFFFF,
          ).withValues(alpha: dark ? 0.75 : 0.95),
      );
      for (int i = 1; i < 11; i++) {
        canvas.drawPath(
          ridge(i * 13.0, i * 0.09),
          line
            ..strokeWidth = 1.4
            ..color = ink.withValues(alpha: (dark ? 0.34 : 0.30) - i * 0.012),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.dark != dark;
}
