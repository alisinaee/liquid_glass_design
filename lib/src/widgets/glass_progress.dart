import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens/apple_theme.dart';

/// Linear or circular progress. Without a [value] it keeps moving, except
/// under reduced motion. It is not glass, so it may lie on glass.
class GlassProgress extends StatefulWidget {
  /// A horizontal bar.
  const GlassProgress.linear({
    super.key,
    this.value,
    this.semanticsLabel = 'Progress',
    this.color,
    this.thickness = 6.0,
  }) : circular = false,
       size = null;

  /// A ring.
  const GlassProgress.circular({
    super.key,
    this.value,
    this.semanticsLabel = 'Progress',
    this.color,
    this.thickness = 3.0,
    double this.size = 24.0,
  }) : circular = true;

  /// Done share from 0 to 1, or `null` when unknown.
  final double? value;

  /// Accessibility label.
  final String semanticsLabel;

  /// Colour of the done part.
  final Color? color;

  /// Stroke width.
  final double thickness;

  /// Whether it is a ring.
  final bool circular;

  /// Diameter of the ring.
  final double? size;

  @override
  State<GlassProgress> createState() => _GlassProgressState();
}

class _GlassProgressState extends State<GlassProgress> with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  bool _calm = false;

  void _sync() {
    final bool moves = widget.value == null && !_calm;
    if (moves && !_turn.isAnimating) {
      _turn.repeat();
    } else if (!moves && _turn.isAnimating) {
      _turn.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _sync();
  }

  @override
  void didUpdateWidget(GlassProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final double? value = widget.value?.clamp(0.0, 1.0);
    final Widget paint = CustomPaint(
      painter: _ProgressPainter(
        turn: _turn,
        value: value,
        calm: _calm,
        circular: widget.circular,
        thickness: widget.thickness,
        color: widget.color ?? theme.colors.sky.line,
        track: theme.colors.label.withValues(alpha: contrast ? 0.45 : 0.16),
        mirrored: Directionality.of(context) == TextDirection.rtl,
      ),
    );
    return Semantics(
      label: widget.semanticsLabel,
      value: value == null ? null : '${(value * 100).round()}%',
      child: widget.circular
          ? SizedBox.square(dimension: widget.size, child: paint)
          : SizedBox(width: double.infinity, height: widget.thickness, child: paint),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter({
    required this.turn,
    required this.value,
    required this.calm,
    required this.circular,
    required this.thickness,
    required this.color,
    required this.track,
    required this.mirrored,
  }) : super(repaint: turn);

  final Animation<double> turn;
  final double? value;
  final bool calm;
  final bool circular;
  final double thickness;
  final Color color;
  final Color track;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final double t = calm ? 0.5 : turn.value;

    if (circular) {
      final Rect ring = (Offset.zero & size).deflate(thickness / 2);
      canvas.drawOval(ring, pen..color = track);
      final double start = -math.pi / 2 + (value == null ? t * math.pi * 2 : 0);
      canvas.drawArc(ring, start, math.pi * 2 * (value ?? 0.25), false, pen..color = color);
      return;
    }
    final double y = size.height / 2;
    final double left = thickness / 2;
    final double width = math.max(0, size.width - thickness);
    canvas.drawLine(Offset(left, y), Offset(left + width, y), pen..color = track);
    final double from = value == null ? (t * 1.35 - 0.35).clamp(0.0, 1.0) : 0.0;
    final double to = value ?? (t * 1.35).clamp(0.0, 1.0);
    if (to > from) {
      canvas.drawLine(
        Offset(left + width * from, y),
        Offset(left + width * to, y),
        pen..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_ProgressPainter old) =>
      old.value != value ||
      old.calm != calm ||
      old.color != color ||
      old.track != track ||
      old.thickness != thickness ||
      old.circular != circular ||
      old.mirrored != mirrored;
}
