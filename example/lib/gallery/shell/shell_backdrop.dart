import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../design/tokens.dart';

/// The very quiet movement behind the shell: soft colour and two thin rings, so that the
/// floating glass has something to bend. It is drawn at half the frame rate.
class ShellBackdrop extends StatefulWidget {
  const ShellBackdrop({super.key});

  @override
  State<ShellBackdrop> createState() => _ShellBackdropState();
}

class _ShellBackdropState extends State<ShellBackdrop>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  late final Ticker _ticker;
  int _frame = 0;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((Duration now) {
      final double dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
      if ((++_frame).isOdd) return;
      _last = now;
      _time.value += dt;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool calm = Motion.calm(context);
    if (calm && _ticker.isActive) {
      _ticker.stop();
    } else if (!calm && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _BackdropPainter(Shade.of(context), _time),
    ),
  );
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.shade, this.time) : super(repaint: time);

  final Shade shade;
  final ValueNotifier<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = shade.page);
    final double t = time.value;
    void glow(double x, double y, double r, Color color) {
      final Offset at = Offset(size.width * x, size.height * y);
      canvas.drawCircle(
        at,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[color, color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: at, radius: r)),
      );
    }

    final double a = shade.dark ? 0.24 : 0.16;
    glow(
      0.08 + 0.05 * math.sin(t * 0.11),
      0.20 + 0.10 * math.cos(t * 0.09),
      380,
      const Color(0xFF3B82F6).withValues(alpha: a),
    );
    glow(
      0.92 + 0.05 * math.cos(t * 0.07),
      0.10 + 0.08 * math.sin(t * 0.13),
      420,
      const Color(0xFF8B5CF6).withValues(alpha: a * 0.8),
    );
    glow(
      0.60 + 0.12 * math.sin(t * 0.08),
      1.02,
      460,
      const Color(0xFF14B8A6).withValues(alpha: a * 0.7),
    );
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = shade.ink.withValues(alpha: 0.09);
    canvas.drawCircle(
      Offset(
        120 + 40 * math.sin(t * 0.17),
        size.height * 0.62 + 60 * math.cos(t * 0.12),
      ),
      150,
      ring,
    );
    canvas.drawCircle(
      Offset(
        size.width * 0.72 + 60 * math.cos(t * 0.1),
        30 + 30 * math.sin(t * 0.15),
      ),
      110,
      ring,
    );
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.shade != shade;
}
