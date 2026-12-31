import 'package:flutter/widgets.dart';

import '../tokens/apple_theme.dart';

/// Apple HIG Liquid Glass slider with continuous or discrete divisions and an
/// interactive glass thumb.
class GlassSlider extends StatefulWidget {
  /// Creates a [GlassSlider].
  const GlassSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.activeColor,
    this.semanticsLabel,
  }) : assert(max > min, 'max must be greater than min');

  /// Current slider value within `[min, max]`.
  final double value;

  /// Callback invoked on change; `null` renders the slider disabled.
  final ValueChanged<double>? onChanged;

  /// Minimum allowed value.
  final double min;

  /// Maximum allowed value.
  final double max;

  /// Optional number of discrete steps.
  final int? divisions;

  /// Optional active track color override.
  final Color? activeColor;

  /// Accessibility label for screen readers.
  final String? semanticsLabel;

  @override
  State<GlassSlider> createState() => _GlassSliderState();
}

class _GlassSliderState extends State<GlassSlider> {
  bool _dragging = false;

  double _normalize(double value) =>
      ((value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);

  double _snap(double raw) {
    double clamped = raw.clamp(widget.min, widget.max);
    final int? divisions = widget.divisions;
    if (divisions != null && divisions > 0) {
      final double step = (widget.max - widget.min) / divisions;
      clamped = widget.min + ((clamped - widget.min) / step).round() * step;
    }
    return clamped.clamp(widget.min, widget.max);
  }

  void _updateFromDx(double dx, double width) {
    final ValueChanged<double>? callback = widget.onChanged;
    if (callback == null || width <= 0) {
      return;
    }
    final double ratio = (dx / width).clamp(0.0, 1.0);
    final double next = _snap(widget.min + ratio * (widget.max - widget.min));
    if (next != widget.value) {
      callback(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool enabled = widget.onChanged != null;
    final double fraction = _normalize(widget.value);
    final Color active = widget.activeColor ?? theme.colors.sky.plate;
    final Color trackBg = theme.brightness == Brightness.dark
        ? const Color(0x36FFFFFF)
        : const Color(0x22000000);

    const double thumbSize = 24.0;
    const double trackHeight = 6.0;

    final Widget sliderBody = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 200.0;
        final double usable = (width - thumbSize).clamp(0.0, double.infinity);
        final double thumbLeft = usable * fraction;

        final Widget visual = SizedBox(
          width: width,
          height: 36.0,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: <Widget>[
              Container(
                width: width,
                height: trackHeight,
                decoration: BoxDecoration(
                  color: trackBg,
                  borderRadius: BorderRadius.circular(trackHeight / 2),
                ),
              ),
              Container(
                width: (thumbLeft + thumbSize / 2).clamp(0.0, width),
                height: trackHeight,
                decoration: BoxDecoration(
                  color: active,
                  borderRadius: BorderRadius.circular(trackHeight / 2),
                ),
              ),
              Positioned(
                left: thumbLeft,
                child: AnimatedScale(
                  scale: _dragging ? 1.16 : 1.0,
                  duration: const Duration(milliseconds: 140),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: BoxDecoration(
                      color: const Color(0xF5FFFFFF),
                      borderRadius: BorderRadius.circular(thumbSize / 2),
                      border: Border.all(
                        color: const Color(0x33FFFFFF),
                        width: 0.75,
                      ),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x38000000),
                          blurRadius: 8.0,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

        final Widget semanticVisual = Semantics(
          slider: true,
          enabled: enabled,
          label: widget.semanticsLabel,
          value: widget.value.toStringAsFixed(2),
          child: enabled ? visual : Opacity(opacity: 0.45, child: visual),
        );

        if (!enabled) {
          return semanticVisual;
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails details) =>
              _updateFromDx(details.localPosition.dx - thumbSize / 2, usable),
          onHorizontalDragStart: (DragStartDetails details) {
            setState(() => _dragging = true);
            _updateFromDx(details.localPosition.dx - thumbSize / 2, usable);
          },
          onHorizontalDragUpdate: (DragUpdateDetails details) =>
              _updateFromDx(details.localPosition.dx - thumbSize / 2, usable),
          onHorizontalDragEnd: (_) => setState(() => _dragging = false),
          onHorizontalDragCancel: () => setState(() => _dragging = false),
          child: semanticVisual,
        );
      },
    );

    return sliderBody;
  }
}
