import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../tokens/apple_theme.dart';
import 'glass_marks.dart';
import 'glass_overlays.dart';
import 'glass_pressable.dart';
import 'glass_wheel.dart';

/// How a [GlassPicker] shows its options.
enum GlassPickerStyle {
  /// A button with the current value that pops up a list, SwiftUI's `.menu`.
  menu,

  /// A snapping wheel with a glass selection band, SwiftUI's `.wheel`.
  wheel,
}

/// Picks one of [options], the counterpart of SwiftUI's `Picker`.
///
/// In [GlassPickerStyle.menu] the button is a glass capsule, plain inside
/// glass, and the chosen row of its list has a check mark. In
/// [GlassPickerStyle.wheel] arrow, Page, Home and End keys turn the wheel,
/// which needs a bounded width.
class GlassPicker<T> extends StatelessWidget {
  /// Creates a [GlassPicker].
  const GlassPicker({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    required this.semanticsLabel,
    this.style = GlassPickerStyle.menu,
    this.menuWidth = 250.0,
    this.tierPolicy,
    this.spec,
    this.focusNode,
    this.enableHaptics = true,
  });

  /// The values and their names, in order.
  final Map<T, String> options;

  /// The chosen value. The first option is shown if it is none of them.
  final T value;

  /// Called with the new value; `null` disables the picker.
  final ValueChanged<T>? onChanged;

  /// Accessibility label: what is picked.
  final String semanticsLabel;

  /// Menu or wheel.
  final GlassPickerStyle style;

  /// Largest width of the menu.
  final double menuWidth;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// Optional external [FocusNode].
  final FocusNode? focusNode;

  /// Whether to emit a selection haptic.
  final bool enableHaptics;

  void _choose(T next) {
    if (next == value) return;
    if (enableHaptics) HapticFeedback.selectionClick();
    onChanged?.call(next);
  }

  Future<void> _open(BuildContext context) => showGlassPopover<void>(
    context: context,
    maxWidth: menuWidth,
    padding: const EdgeInsets.all(6.0),
    tierPolicy: tierPolicy,
    spec: spec,
    builder: (BuildContext menu) => IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final MapEntry<T, String> option in options.entries)
            _PickerRow(
              label: option.value,
              selected: option.key == value,
              onPressed: () {
                Navigator.of(menu).pop();
                _choose(option.key);
              },
            ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();
    final AppleThemeData theme = AppleTheme.of(context);
    final List<T> keys = options.keys.toList();
    final int index = keys.indexOf(value).clamp(0, keys.length - 1);

    if (style == GlassPickerStyle.wheel) {
      return GlassWheelFrame(
        tierPolicy: tierPolicy,
        spec: spec,
        child: GlassWheel(
          count: keys.length,
          index: index,
          labelOf: (int i) => options[keys[i]]!,
          onChanged: onChanged == null ? null : (int i) => onChanged!(keys[i]),
          semanticsLabel: semanticsLabel,
          focusNode: focusNode,
          enableHaptics: enableHaptics,
        ),
      );
    }

    final bool enabled = onChanged != null;
    return GlassPlate(
      radius: theme.radii.pill,
      tierPolicy: tierPolicy,
      spec: spec,
      // The builder gives the render box of this button to anchor the menu to.
      child: Builder(
        builder: (BuildContext anchor) => MergeSemantics(
          child: Semantics(
            value: options[keys[index]],
            child: GlassPressable(
              onPressed: enabled ? () => unawaited(_open(anchor)) : null,
              semanticsLabel: semanticsLabel,
              focusNode: focusNode,
              enableHaptics: enableHaptics,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      options[keys[index]]!,
                      style: theme.typography.subheadline.copyWith(
                        color: theme.colors.label,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6.0),
                  GlassMark(GlassMarkShape.upDown, size: 14.0, color: theme.colors.label),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerRow extends StatefulWidget {
  const _PickerRow({required this.label, required this.selected, required this.onPressed});

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  State<_PickerRow> createState() => _PickerRowState();
}

class _PickerRowState extends State<_PickerRow> {
  @override
  void initState() {
    super.initState();
    // A long list opens at the chosen row.
    if (widget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(Scrollable.ensureVisible(context, alignment: 0.5));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return GlassPressable(
      onPressed: widget.onPressed,
      semanticsLabel: widget.label,
      selected: widget.selected,
      autofocus: widget.selected,
      radius: theme.radii.tap,
      enableHaptics: false,
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 24.0,
            child: widget.selected
                ? GlassMark(GlassMarkShape.check, size: 16.0, color: theme.colors.label)
                : null,
          ),
          Expanded(
            child: Text(
              widget.label,
              style: theme.typography.subheadline.copyWith(color: theme.colors.label),
            ),
          ),
        ],
      ),
    );
  }
}
