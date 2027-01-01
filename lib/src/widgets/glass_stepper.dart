import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../tokens/apple_theme.dart';
import 'glass_glyph.dart';
import 'glass_pressable.dart';

/// A minus and a plus button on one glass capsule. Arrow keys change the value
/// while either has focus.
class GlassStepper extends StatelessWidget {
  /// Creates a [GlassStepper].
  const GlassStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticsLabel,
    this.min = 0.0,
    this.max = 100.0,
    this.step = 1.0,
    this.formatValue,
    this.decreaseSemanticsLabel = 'Decrease',
    this.increaseSemanticsLabel = 'Increase',
    this.tierPolicy,
    this.spec,
    this.enableHaptics = true,
  }) : assert(min <= max),
       assert(step > 0);

  /// Current value.
  final double value;

  /// Called with the new value; `null` disables the stepper.
  final ValueChanged<double>? onChanged;

  /// Accessibility label saying what is counted.
  final String semanticsLabel;

  /// Smallest value.
  final double min;

  /// Largest value.
  final double max;

  /// Change per press.
  final double step;

  /// Text of a value for screen readers.
  final String Function(double value)? formatValue;

  /// Accessibility label of the minus button.
  final String decreaseSemanticsLabel;

  /// Accessibility label of the plus button.
  final String increaseSemanticsLabel;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// Whether to trigger selection haptics.
  final bool enableHaptics;

  double _next(int direction) => (value + step * direction).clamp(min, max);

  String _format(double v) =>
      formatValue?.call(v) ?? (v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(2));

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final bool canDecrease = onChanged != null && value > min;
    final bool canIncrease = onChanged != null && value < max;
    void change(int direction) {
      if (direction < 0 ? canDecrease : canIncrease) {
        onChanged!(_next(direction));
      }
    }

    Widget button(GlassGlyphShape shape, String label, bool enabled, int direction) =>
        GlassPressable(
          onPressed: enabled ? () => change(direction) : null,
          semanticsLabel: label,
          enableHaptics: enableHaptics,
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: GlassGlyph(shape, size: 18.0, color: theme.colors.label),
        );

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => change(1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => change(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => change(rtl ? -1 : 1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => change(rtl ? 1 : -1),
      },
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: semanticsLabel,
        value: _format(value),
        increasedValue: canIncrease ? _format(_next(1)) : null,
        decreasedValue: canDecrease ? _format(_next(-1)) : null,
        onIncrease: canIncrease ? () => change(1) : null,
        onDecrease: canDecrease ? () => change(-1) : null,
        child: GlassPlate(
          radius: theme.radii.pill,
          tierPolicy: tierPolicy,
          spec: spec,
          padding: const EdgeInsets.all(3.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              button(GlassGlyphShape.minus, decreaseSemanticsLabel, canDecrease, -1),
              SizedBox(width: 1.0, height: 20.0, child: ColoredBox(color: theme.colors.separator)),
              button(GlassGlyphShape.plus, increaseSemanticsLabel, canIncrease, 1),
            ],
          ),
        ),
      ),
    );
  }
}
