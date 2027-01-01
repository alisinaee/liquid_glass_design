import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../tokens/apple_theme.dart';
import 'glass_glyph.dart';
import 'glass_pressable.dart';

/// A compact capsule for a filter, choice or tag. On its own it is glass;
/// inside glass it is plain.
class GlassChip extends StatelessWidget {
  /// Creates a [GlassChip].
  const GlassChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onPressed,
    this.onDeleted,
    this.semanticsLabel,
    this.deleteSemanticsLabel = 'Remove',
    this.tierPolicy,
    this.spec,
    this.enableHaptics = true,
  });

  /// Chip text.
  final String label;

  /// Optional leading icon.
  final Widget? icon;

  /// Whether it is chosen.
  final bool selected;

  /// Called on tap, Enter or Space.
  final VoidCallback? onPressed;

  /// Adds a remove button; Delete and Backspace call it too.
  final VoidCallback? onDeleted;

  /// Accessibility label, [label] when omitted.
  final String? semanticsLabel;

  /// Accessibility label of the remove button.
  final String deleteSemanticsLabel;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// Whether to trigger selection haptics.
  final bool enableHaptics;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final Color ink = theme.colors.label;
    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          IconTheme.merge(
            data: IconThemeData(color: ink, size: 16.0),
            child: icon!,
          ),
          const SizedBox(width: 6.0),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.subheadline.copyWith(
              color: ink,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
    final Color? fill = selected ? theme.colors.sky.plate.withValues(alpha: 0.35) : null;

    Widget chip = GlassPlate(
      radius: theme.radii.pill,
      tierPolicy: tierPolicy,
      spec: spec,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            child: onPressed == null
                // A label only: no button for screen readers or the keyboard.
                ? Semantics(
                    label: semanticsLabel ?? label,
                    selected: selected,
                    excludeSemantics: true,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44.0),
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: 14.0,
                          end: onDeleted == null ? 14.0 : 2.0,
                        ),
                        child: Center(widthFactor: 1.0, heightFactor: 1.0, child: content),
                      ),
                    ),
                  )
                : GlassPressable(
                    onPressed: onPressed,
                    semanticsLabel: semanticsLabel ?? label,
                    selected: selected,
                    fill: fill,
                    enableHaptics: enableHaptics,
                    padding: EdgeInsetsDirectional.only(
                      start: 14.0,
                      end: onDeleted == null ? 14.0 : 2.0,
                    ),
                    child: content,
                  ),
          ),
          if (onDeleted != null)
            GlassPressable(
              onPressed: onDeleted,
              semanticsLabel: '$deleteSemanticsLabel ${semanticsLabel ?? label}',
              enableHaptics: enableHaptics,
              child: GlassGlyph(GlassGlyphShape.close, size: 14.0, color: ink),
            ),
        ],
      ),
    );
    if (onDeleted != null) {
      chip = CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.delete): onDeleted!,
          const SingleActivator(LogicalKeyboardKey.backspace): onDeleted!,
        },
        child: chip,
      );
    }
    return chip;
  }
}
