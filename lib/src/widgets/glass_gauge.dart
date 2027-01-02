import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens/apple_theme.dart';

/// Shows where a value lies in a range, the counterpart of SwiftUI's `Gauge`
/// with a capacity style. It is not glass, so it may lie on glass.
class GlassGauge extends StatelessWidget {
  /// A horizontal capacity bar with the label above it.
  const GlassGauge.linear({
    super.key,
    required this.value,
    required this.label,
    this.min = 0.0,
    this.max = 1.0,
    this.currentValueLabel,
    this.minLabel,
    this.maxLabel,
    this.color,
    this.gradient,
    this.thickness = 10.0,
  }) : assert(max > min),
       circular = false,
       size = null;

  /// A ring open at the bottom, with the value inside it.
  const GlassGauge.circular({
    super.key,
    required this.value,
    required this.label,
    this.min = 0.0,
    this.max = 1.0,
    this.currentValueLabel,
    this.minLabel,
    this.maxLabel,
    this.color,
    this.gradient,
    this.thickness = 8.0,
    double this.size = 88.0,
  }) : assert(max > min),
       circular = true;

  /// The value, kept within [min] and [max].
  final double value;

  /// What is measured.
  final String label;

  /// Start of the range.
  final double min;

  /// End of the range.
  final double max;

  /// The value in words, a percentage by default.
  final String? currentValueLabel;

  /// Text at the start of the range.
  final String? minLabel;

  /// Text at the end of the range.
  final String? maxLabel;

  /// Colour of the filled part.
  final Color? color;

  /// Colours along the range, used instead of [color].
  final List<Color>? gradient;

  /// Width of the track.
  final double thickness;

  /// Whether it is a ring.
  final bool circular;

  /// Diameter of the ring.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final double share = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final String current = currentValueLabel ?? '${(share * 100).round()}%';
    final TextStyle small = theme.typography.footnote.copyWith(color: theme.colors.secondaryLabel);
    final TextStyle ink = theme.typography.subheadline.copyWith(
      color: theme.colors.label,
      fontWeight: FontWeight.w600,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final CustomPainter painter = _GaugePainter(
      share: share,
      circular: circular,
      thickness: thickness,
      color: color ?? theme.colors.sky.line,
      gradient: gradient,
      track: theme.colors.label.withValues(alpha: contrast ? 0.45 : 0.16),
      mirrored: Directionality.of(context) == TextDirection.rtl,
    );
    final Widget ends = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        for (final String text in <String>[minLabel ?? '', maxLabel ?? ''])
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text, style: small),
            ),
          ),
      ],
    );
    final bool hasEnds = minLabel != null || maxLabel != null;

    final Widget body = circular
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox.square(
                dimension: size,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Positioned.fill(child: CustomPaint(painter: painter)),
                    Padding(
                      padding: EdgeInsets.all(thickness + 6.0),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(current, style: ink),
                      ),
                    ),
                    if (hasEnds)
                      Positioned(
                        left: size! * 0.18,
                        right: size! * 0.18,
                        bottom: 0,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(width: size! * 0.64, child: ends),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4.0),
              Text(label, style: small, textAlign: TextAlign.center),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(label, style: ink.copyWith(fontWeight: FontWeight.w400)),
                  ),
                  const SizedBox(width: 8.0),
                  Text(current, style: ink),
                ],
              ),
              const SizedBox(height: 6.0),
              SizedBox(
                height: thickness,
                child: CustomPaint(painter: painter),
              ),
              if (hasEnds) ...<Widget>[const SizedBox(height: 4.0), ends],
            ],
          );

    return Semantics(
      container: true,
      label: label,
      value: current,
      excludeSemantics: true,
      child: body,
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.share,
    required this.circular,
    required this.thickness,
    required this.color,
    required this.gradient,
    required this.track,
    required this.mirrored,
  });

  final double share;
  final bool circular;
  final double thickness;
  final Color color;
  final List<Color>? gradient;
  final Color track;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final Rect rect = Offset.zero & size;
    final Paint pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    final Paint fill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..color = color;

    if (circular) {
      final Rect ring = rect.deflate(thickness / 2);
      const double start = math.pi * 0.75;
      const double sweep = math.pi * 1.5;
      if (gradient != null) {
        // The seam lies in the gap, clear of the round ends.
        fill.shader = SweepGradient(
          startAngle: math.pi * 0.25,
          endAngle: math.pi * 1.75,
          colors: gradient!,
          transform: const GradientRotation(math.pi / 2),
        ).createShader(rect);
      }
      canvas.drawArc(ring, start, sweep, false, pen..color = track);
      if (share > 0) canvas.drawArc(ring, start, sweep * share, false, fill);
      return;
    }
    if (gradient != null) fill.shader = LinearGradient(colors: gradient!).createShader(rect);
    final double y = size.height / 2;
    final double left = thickness / 2;
    final double width = math.max(0, size.width - thickness);
    canvas.drawLine(Offset(left, y), Offset(left + width, y), pen..color = track);
    if (share > 0) canvas.drawLine(Offset(left, y), Offset(left + width * share, y), fill);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.share != share ||
      old.circular != circular ||
      old.thickness != thickness ||
      old.color != color ||
      old.gradient != gradient ||
      old.track != track ||
      old.mirrored != mirrored;
}
