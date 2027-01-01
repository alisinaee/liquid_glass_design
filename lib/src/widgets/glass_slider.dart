import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../tokens/apple_theme.dart';
import 'glass_knob.dart';

/// Apple HIG Liquid Glass slider with continuous or discrete divisions and an
/// interactive glass thumb.
///
/// With focus, the arrow keys move it by one division, or by 5 % without
/// [divisions], and Home and End go to the ends. Left and right follow the text
/// direction, as does the track. Screen readers can increase and decrease it.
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
    this.focusNode,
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

  /// Optional external [FocusNode].
  final FocusNode? focusNode;

  @override
  State<GlassSlider> createState() => _GlassSliderState();
}

// A move by keyboard: so many steps up or down. Infinite for Home and End.
class _MoveIntent extends Intent {
  const _MoveIntent(this.steps);

  final double steps;
}

class _GlassSliderState extends State<GlassSlider> {
  bool _dragging = false;
  bool _ring = false;
  bool _focused = false;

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

  double _moved(double steps) {
    final int? divisions = widget.divisions;
    final double range = widget.max - widget.min;
    final double step = divisions != null && divisions > 0 ? range / divisions : range * 0.05;
    if (steps.isInfinite) return steps < 0 ? widget.min : widget.max;
    return _snap(widget.value + steps * step);
  }

  void _move(double steps) {
    final double next = _moved(steps);
    if (next != widget.value) widget.onChanged?.call(next);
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
    const double ringSize = 32.0;
    final bool rtl = Directionality.maybeOf(context) == TextDirection.rtl;

    final Widget sliderBody = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite ? constraints.maxWidth : 200.0;
        final double usable = (width - thumbSize).clamp(0.0, double.infinity);
        // How far the thumb is from the start of the track.
        final double thumbStart = usable * fraction;
        double fromStart(double dx) => (rtl ? width - dx : dx) - thumbSize / 2;

        final Widget visual = SizedBox(
          width: width,
          height: 36.0,
          child: Stack(
            alignment: rtl ? Alignment.centerRight : Alignment.centerLeft,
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
                width: (thumbStart + thumbSize / 2).clamp(0.0, width),
                height: trackHeight,
                decoration: BoxDecoration(
                  color: active,
                  borderRadius: BorderRadius.circular(trackHeight / 2),
                ),
              ),
              if (_ring && enabled)
                Positioned(
                  left: rtl ? null : thumbStart - (ringSize - thumbSize) / 2,
                  right: rtl ? thumbStart - (ringSize - thumbSize) / 2 : null,
                  width: ringSize,
                  height: ringSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.colors.sky.line, width: 2.0),
                    ),
                  ),
                ),
              Positioned(
                left: rtl ? null : thumbStart,
                right: rtl ? thumbStart : null,
                child: GlassKnob(
                  size: thumbSize,
                  touched: _dragging,
                  before: active,
                  after: trackBg,
                  band: 0.42,
                  grow: 1.45,
                  reduceMotion: MediaQuery.maybeDisableAnimationsOf(context) ?? false,
                ),
              ),
            ],
          ),
        );

        String text(double value) => value.toStringAsFixed(2);
        final Widget semanticVisual = Semantics(
          container: true,
          slider: true,
          enabled: enabled,
          focusable: enabled,
          focused: enabled ? _focused : null,
          label: widget.semanticsLabel,
          value: text(widget.value),
          increasedValue: enabled ? text(_moved(1)) : null,
          decreasedValue: enabled ? text(_moved(-1)) : null,
          onIncrease: enabled ? () => _move(1) : null,
          onDecrease: enabled ? () => _move(-1) : null,
          child: enabled ? visual : Opacity(opacity: 0.45, child: visual),
        );

        if (!enabled) {
          return semanticVisual;
        }

        final Widget touch = GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: (TapDownDetails details) {
            setState(() => _dragging = true);
            _updateFromDx(fromStart(details.localPosition.dx), usable);
          },
          onTapUp: (_) => setState(() => _dragging = false),
          // Also when a drag takes over, which then holds it again.
          onTapCancel: () => setState(() => _dragging = false),
          onHorizontalDragStart: (DragStartDetails details) {
            setState(() => _dragging = true);
            _updateFromDx(fromStart(details.localPosition.dx), usable);
          },
          onHorizontalDragUpdate: (DragUpdateDetails details) =>
              _updateFromDx(fromStart(details.localPosition.dx), usable),
          onHorizontalDragEnd: (_) => setState(() => _dragging = false),
          onHorizontalDragCancel: () => setState(() => _dragging = false),
          child: semanticVisual,
        );

        return FocusableActionDetector(
          focusNode: widget.focusNode,
          includeFocusSemantics: false,
          mouseCursor: SystemMouseCursors.click,
          onShowFocusHighlight: (bool value) => setState(() => _ring = value),
          onFocusChange: (bool value) => setState(() => _focused = value),
          shortcuts: <ShortcutActivator, Intent>{
            const SingleActivator(LogicalKeyboardKey.arrowRight): _MoveIntent(rtl ? -1 : 1),
            const SingleActivator(LogicalKeyboardKey.arrowLeft): _MoveIntent(rtl ? 1 : -1),
            const SingleActivator(LogicalKeyboardKey.arrowUp): const _MoveIntent(1),
            const SingleActivator(LogicalKeyboardKey.arrowDown): const _MoveIntent(-1),
            const SingleActivator(LogicalKeyboardKey.home): const _MoveIntent(-double.infinity),
            const SingleActivator(LogicalKeyboardKey.end): const _MoveIntent(double.infinity),
          },
          actions: <Type, Action<Intent>>{
            _MoveIntent: CallbackAction<_MoveIntent>(
              onInvoke: (_MoveIntent intent) {
                _move(intent.steps);
                return null;
              },
            ),
          },
          child: touch,
        );
      },
    );

    return sliderBody;
  }
}
