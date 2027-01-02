import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../geometry/superellipse.dart';
import '../tokens/apple_theme.dart';
import 'glass_pressable.dart';

/// Rows a wheel shows at once.
const int _rows = 5;

/// Height of one row: at least a finger's width, more for large text. Internal.
double glassWheelExtent(BuildContext context) =>
    math.max(44.0, MediaQuery.textScalerOf(context).scale(17.0) * 1.6);

/// The selection band behind one or more [GlassWheel]s. It is glass on its own
/// and a plain plate when it already lies on glass. Internal.
class GlassWheelFrame extends StatelessWidget {
  /// Creates a [GlassWheelFrame].
  const GlassWheelFrame({super.key, required this.child, this.tierPolicy, this.spec});

  /// The wheels.
  final Widget child;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final double extent = glassWheelExtent(context);
    return SizedBox(
      height: extent * _rows,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 0,
            right: 0,
            top: extent * (_rows ~/ 2),
            height: extent,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: ShapeDecoration(
                shape: SuperellipseBorder(
                  radius: theme.radii.tap,
                  side: contrast
                      ? BorderSide(color: theme.colors.label, width: 1.5)
                      : BorderSide.none,
                ),
              ),
              child: GlassPlate(
                radius: theme.radii.tap,
                tierPolicy: tierPolicy,
                spec: spec,
                child: const SizedBox.expand(),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

// A move by keyboard: so many rows. Large for Home and End.
class _StepIntent extends Intent {
  const _StepIntent(this.rows);

  final int rows;
}

/// One snapping column of rows. The middle row is the chosen one and is
/// magnified. Arrow, Page, Home and End keys move it, and screen readers can
/// increase and decrease it. Internal.
class GlassWheel extends StatefulWidget {
  /// Creates a [GlassWheel].
  const GlassWheel({
    super.key,
    required this.count,
    required this.index,
    required this.labelOf,
    required this.onChanged,
    required this.semanticsLabel,
    this.focusNode,
    this.enableHaptics = true,
  });

  /// Number of rows.
  final int count;

  /// The chosen row.
  final int index;

  /// Text of a row.
  final String Function(int index) labelOf;

  /// Called when another row is chosen; `null` disables the wheel.
  final ValueChanged<int>? onChanged;

  /// Accessibility label.
  final String semanticsLabel;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to emit a selection haptic.
  final bool enableHaptics;

  @override
  State<GlassWheel> createState() => _GlassWheelState();
}

class _GlassWheelState extends State<GlassWheel> {
  late final FixedExtentScrollController _scroll = FixedExtentScrollController(
    initialItem: widget.index,
  );
  // The row it is being sent to; rows it passes on the way are not reported.
  int? _sentTo;
  int _sends = 0;
  bool _ring = false;
  bool _focused = false;

  int _clamp(int index) => index.clamp(0, widget.count - 1);

  Future<void> _send(int index) async {
    if (!_scroll.hasClients) return;
    final int send = ++_sends;
    _sentTo = index;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _scroll.jumpToItem(index);
    } else {
      await _scroll.animateToItem(
        index,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
    if (send == _sends) _sentTo = null;
  }

  void _choose(int index) {
    if (widget.onChanged == null || index == widget.index) return;
    if (widget.enableHaptics) HapticFeedback.selectionClick();
    widget.onChanged!(index);
  }

  void _step(int rows) {
    final int next = _clamp(widget.index + rows);
    unawaited(_send(next));
    _choose(next);
  }

  @override
  void didUpdateWidget(GlassWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index && oldWidget.count == widget.count) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final int index = _clamp(widget.index);
      if (_sentTo != index && _scroll.selectedItem != index) unawaited(_send(index));
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool enabled = widget.onChanged != null;
    final bool contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final double extent = glassWheelExtent(context);
    final TextStyle style = theme.typography.body.copyWith(color: theme.colors.label);

    final Widget wheel = ScrollConfiguration(
      // Also dragged with a mouse.
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
        scrollbars: false,
        overscroll: false,
      ),
      child: ListWheelScrollView.useDelegate(
        controller: _scroll,
        itemExtent: extent,
        diameterRatio: 1.6,
        useMagnifier: true,
        magnification: 1.14,
        overAndUnderCenterOpacity: contrast ? 0.8 : 0.5,
        physics: enabled ? const FixedExtentScrollPhysics() : const NeverScrollableScrollPhysics(),
        onSelectedItemChanged: (int index) {
          if (_sentTo == null) _choose(index);
        },
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: widget.count,
          builder: (BuildContext context, int index) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? () => _step(index - widget.index) : null,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(widget.labelOf(index), style: style),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final int index = _clamp(widget.index);
    return Semantics(
      container: true,
      slider: true,
      enabled: enabled,
      focusable: enabled,
      focused: enabled ? _focused : null,
      label: widget.semanticsLabel,
      value: widget.labelOf(index),
      increasedValue: enabled ? widget.labelOf(_clamp(index + 1)) : null,
      decreasedValue: enabled ? widget.labelOf(_clamp(index - 1)) : null,
      onIncrease: enabled ? () => _step(1) : null,
      onDecrease: enabled ? () => _step(-1) : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: widget.focusNode,
        includeFocusSemantics: false,
        onShowFocusHighlight: (bool value) => setState(() => _ring = value),
        onFocusChange: (bool value) => setState(() => _focused = value),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(-1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(1),
          SingleActivator(LogicalKeyboardKey.pageUp): _StepIntent(-_rows),
          SingleActivator(LogicalKeyboardKey.pageDown): _StepIntent(_rows),
          SingleActivator(LogicalKeyboardKey.home): _StepIntent(-100000),
          SingleActivator(LogicalKeyboardKey.end): _StepIntent(100000),
        },
        actions: <Type, Action<Intent>>{
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (_StepIntent intent) {
              _step(intent.rows);
              return null;
            },
          ),
        },
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: SuperellipseBorder(
              radius: theme.radii.tap,
              side: _ring ? BorderSide(color: theme.colors.sky.line, width: 2.0) : BorderSide.none,
            ),
          ),
          child: Opacity(opacity: enabled ? 1.0 : 0.45, child: wheel),
        ),
      ),
    );
  }
}
