import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../geometry/superellipse.dart';
import '../tokens/apple_theme.dart';
import 'glass_pressable.dart';

/// Dots showing the current page. As on iOS, tapping the leading or trailing
/// half goes one page back or on; arrow keys do the same.
class GlassPageControl extends StatefulWidget {
  /// Creates a [GlassPageControl].
  const GlassPageControl({
    super.key,
    required this.count,
    required this.currentIndex,
    this.onChanged,
    this.semanticsLabel = 'Page',
    this.formatValue,
    this.tierPolicy,
    this.spec,
    this.focusNode,
    this.enableHaptics = true,
  }) : assert(count > 0);

  /// Number of pages.
  final int count;

  /// Zero-based current page.
  final int currentIndex;

  /// Called with the chosen page; `null` makes it show only.
  final ValueChanged<int>? onChanged;

  /// Accessibility label.
  final String semanticsLabel;

  /// Accessibility value of a page; "2 of 5" when omitted.
  final String Function(int index, int count)? formatValue;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// Optional external [FocusNode].
  final FocusNode? focusNode;

  /// Whether to trigger selection haptics.
  final bool enableHaptics;

  @override
  State<GlassPageControl> createState() => _GlassPageControlState();
}

class _GlassPageControlState extends State<GlassPageControl> {
  bool _ring = false;

  int get _index => widget.currentIndex.clamp(0, widget.count - 1);

  void _go(int step) {
    final int next = (_index + step).clamp(0, widget.count - 1);
    if (widget.onChanged == null || next == _index) return;
    if (widget.enableHaptics) HapticFeedback.selectionClick();
    widget.onChanged!(next);
  }

  String _value(int index) =>
      widget.formatValue?.call(index, widget.count) ?? '${index + 1} of ${widget.count}';

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final bool enabled = widget.onChanged != null;
    final bool back = enabled && _index > 0;
    final bool on = enabled && _index < widget.count - 1;
    final bool reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Semantics(
      container: true,
      label: widget.semanticsLabel,
      value: _value(_index),
      increasedValue: on ? _value(_index + 1) : null,
      decreasedValue: back ? _value(_index - 1) : null,
      onIncrease: on ? () => _go(1) : null,
      onDecrease: back ? () => _go(-1) : null,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: widget.focusNode,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (bool value) => setState(() => _ring = value),
        shortcuts: <ShortcutActivator, Intent>{
          const SingleActivator(LogicalKeyboardKey.arrowRight): _PageIntent(rtl ? -1 : 1),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): _PageIntent(rtl ? 1 : -1),
        },
        actions: <Type, Action<Intent>>{
          _PageIntent: CallbackAction<_PageIntent>(
            onInvoke: (_PageIntent intent) {
              _go(intent.step);
              return null;
            },
          ),
        },
        child: Builder(
          builder: (BuildContext context) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: enabled
                ? (TapUpDetails details) {
                    final bool right = details.localPosition.dx > context.size!.width / 2;
                    _go(right != rtl ? 1 : -1);
                  }
                : null,
            child: GlassPlate(
              radius: theme.radii.pill,
              tierPolicy: widget.tierPolicy,
              spec: widget.spec,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: SuperellipseBorder(
                    radius: theme.radii.pill,
                    side: _ring
                        ? BorderSide(color: theme.colors.sky.line, width: 2.0)
                        : BorderSide.none,
                  ),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44.0, minWidth: 88.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14.0),
                    child: Center(
                      widthFactor: 1.0,
                      heightFactor: 1.0,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            for (int i = 0; i < widget.count; i++)
                              AnimatedContainer(
                                duration: reduceMotion
                                    ? Duration.zero
                                    : const Duration(milliseconds: 200),
                                width: 8.0,
                                height: 8.0,
                                margin: const EdgeInsets.symmetric(horizontal: 4.0),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i == _index
                                      ? theme.colors.label
                                      : theme.colors.label.withValues(alpha: 0.3),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageIntent extends Intent {
  const _PageIntent(this.step);

  final int step;
}
