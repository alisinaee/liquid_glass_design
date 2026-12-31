import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../geometry/superellipse.dart';
import '../tokens/apple_theme.dart';

/// Segmented control with a sliding Liquid Glass active pill indicator.
class GlassSegmentedControl<T> extends StatelessWidget {
  /// Creates a [GlassSegmentedControl].
  const GlassSegmentedControl({
    super.key,
    required this.children,
    required this.groupValue,
    required this.onValueChanged,
    this.padding = const EdgeInsets.all(3.0),
    this.borderRadius,
    this.tierPolicy,
    this.spec,
    this.enableHaptics = true,
  });

  /// Map of segment value to widget label.
  final Map<T, Widget> children;

  /// Currently selected segment value.
  final T groupValue;

  /// Called when the user selects a segment; `null` disables interaction.
  final ValueChanged<T>? onValueChanged;

  /// Padding around the inner sliding indicator track.
  final EdgeInsetsGeometry padding;

  /// Optional outer superellipse radius override.
  final double? borderRadius;

  /// Optional rendering tier override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// Whether to emit selection-click haptics on value change.
  final bool enableHaptics;

  void _select(T value) {
    final ValueChanged<T>? callback = onValueChanged;
    if (callback == null || value == groupValue) {
      return;
    }
    if (enableHaptics) {
      HapticFeedback.selectionClick();
    }
    callback(value);
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool enabled = onValueChanged != null;
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final double outerRadius = borderRadius ?? theme.radii.pill;
    final List<MapEntry<T, Widget>> entries = children.entries.toList();
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    int selectedIndex =
        entries.indexWhere((MapEntry<T, Widget> e) => e.key == groupValue);
    if (selectedIndex < 0) {
      selectedIndex = 0;
    }

    final Color thumbColor = theme.brightness == Brightness.dark
        ? const Color(0x36FFFFFF)
        : const Color(0xE6FFFFFF);

    final Color selectedBorder = theme.brightness == Brightness.dark
        ? const Color(0x40FFFFFF)
        : const Color(0x26000000);

    final Widget track = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : entries.length * 88.0;
        final double segmentWidth = width / entries.length;

        return SizedBox(
          width: width,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: <Widget>[
              AnimatedPositioned(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                left: segmentWidth * selectedIndex,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: thumbColor,
                    shape: SuperellipseBorder(
                      radius: (outerRadius - 3.0).clamp(4.0, 999.0),
                      side: BorderSide(color: selectedBorder, width: 0.75),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (final MapEntry<T, Widget> entry in entries)
                    Expanded(
                      child: _SegmentItem(
                        selected: entry.key == groupValue,
                        enabled: enabled,
                        onTap: () => _select(entry.key),
                        child: entry.value,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );

    final Widget control = GlassSurface(
      spec: spec ?? theme.glass,
      tierPolicy: tierPolicy,
      borderRadius: outerRadius,
      padding: padding,
      child: track,
    );

    if (!enabled) {
      return AbsorbPointer(
        child: Opacity(opacity: 0.45, child: control),
      );
    }

    return control;
  }
}

class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.selected,
    required this.enabled,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final bool enabled;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final Color ink =
        selected ? theme.colors.label : theme.colors.secondaryLabel;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      onTap: enabled ? onTap : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: FocusableActionDetector(
          enabled: enabled,
          mouseCursor:
              enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                onTap();
                return null;
              },
            ),
          },
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 12.0, vertical: 7.0),
            child: DefaultTextStyle.merge(
              textAlign: TextAlign.center,
              style: theme.typography.footnote.copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: ink,
              ),
              child: Center(
                heightFactor: 1.0,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
