import 'dart:math' as math;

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
    this.neutralValue,
    this.showTicks = false,
    this.ticks,
    this.minimumLabel,
    this.maximumLabel,
    this.showThumb = true,
  }) : assert(max > min, 'max must be greater than min'),
       assert(neutralValue == null || (neutralValue >= min && neutralValue <= max));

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

  /// Where the fill starts, SwiftUI's `neutralValue`. The start of the track if `null`.
  final double? neutralValue;

  /// Whether a mark is drawn at every one of the [divisions].
  final bool showTicks;

  /// Values that get a mark, instead of those of [showTicks].
  final List<double>? ticks;

  /// Text or icon before the track, SwiftUI's `minimumValueLabel`.
  final Widget? minimumLabel;

  /// Text or icon after the track, SwiftUI's `maximumValueLabel`.
  final Widget? maximumLabel;

  /// Whether there is a thumb, SwiftUI's `sliderThumbVisibility`. Without it the track is
  /// thicker and is dragged itself.
  final bool showThumb;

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

    final double thumbSize = widget.showThumb ? 24.0 : 0.0;
    final double trackHeight = widget.showThumb ? 6.0 : 12.0;
    const double ringSize = 32.0;
    final double? neutral = widget.neutralValue;
    final int? divisions = widget.divisions;
    final List<double> ticks =
        widget.ticks ??
        <double>[
          if (widget.showTicks && divisions != null && divisions > 0)
            for (int i = 0; i <= divisions; i++)
              widget.min + (widget.max - widget.min) * i / divisions,
        ];
    final bool rtl = Directionality.maybeOf(context) == TextDirection.rtl;

    final Widget sliderBody = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite ? constraints.maxWidth : 200.0;
        final double usable = (width - thumbSize).clamp(0.0, double.infinity);
        // How far the thumb is from the start of the track.
        final double thumbStart = usable * fraction;
        double place(double value) => thumbSize / 2 + usable * _normalize(value);
        final bool below = neutral != null && widget.value < neutral;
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
              if (neutral == null)
                Container(
                  width: (thumbStart + thumbSize / 2).clamp(0.0, width),
                  height: trackHeight,
                  decoration: BoxDecoration(
                    color: active,
                    borderRadius: BorderRadius.circular(trackHeight / 2),
                  ),
                )
              else ...<Widget>[
                PositionedDirectional(
                  start: math.min(place(neutral), place(widget.value)),
                  top: 18.0 - trackHeight / 2,
                  width: (place(widget.value) - place(neutral)).abs(),
                  height: trackHeight,
                  child: ColoredBox(color: active),
                ),
                PositionedDirectional(
                  start: place(neutral) - 1.0,
                  top: 18.0 - trackHeight,
                  width: 2.0,
                  height: trackHeight * 2,
                  child: ColoredBox(color: theme.colors.secondaryLabel),
                ),
              ],
              for (final double tick in ticks)
                PositionedDirectional(
                  start: (place(tick) - 1.5).clamp(0.0, math.max(0.0, width - 3.0)),
                  top: 31.0,
                  width: 3.0,
                  height: 3.0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colors.secondaryLabel,
                    ),
                  ),
                ),
              if (_ring && enabled && !widget.showThumb)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 18.0 - trackHeight / 2 - 3.0,
                  height: trackHeight + 6.0,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: StadiumBorder(
                        side: BorderSide(color: theme.colors.sky.line, width: 2.0),
                      ),
                    ),
                  ),
                ),
              if (_ring && enabled && widget.showThumb)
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
              if (widget.showThumb)
                Positioned(
                  left: rtl ? null : thumbStart,
                  right: rtl ? thumbStart : null,
                  child: GlassKnob(
                    size: thumbSize,
                    touched: _dragging,
                    before: below ? trackBg : active,
                    after: below ? active : trackBg,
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

    final Widget? low = widget.minimumLabel;
    final Widget? high = widget.maximumLabel;
    if (low == null && high == null) return sliderBody;
    Widget label(Widget child) => IconTheme.merge(
      data: IconThemeData(color: theme.colors.secondaryLabel, size: 18.0),
      child: DefaultTextStyle.merge(
        style: theme.typography.footnote.copyWith(color: theme.colors.secondaryLabel),
        child: child,
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (low != null) ...<Widget>[label(low), const SizedBox(width: 8.0)],
        Flexible(child: sliderBody),
        if (high != null) ...<Widget>[const SizedBox(width: 8.0), label(high)],
      ],
    );
  }
}
