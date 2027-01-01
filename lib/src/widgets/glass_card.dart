import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../tokens/apple_theme.dart';
import 'glass_pressable.dart';

/// A rounded panel of content on glass, plain when it already lies on glass.
/// With [onPressed] the whole card is one button.
class GlassCard extends StatelessWidget {
  /// Creates a [GlassCard].
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.onPressed,
    this.semanticsLabel,
    this.borderRadius,
    this.tierPolicy,
    this.spec,
    this.enableHaptics = true,
  });

  /// Card content.
  final Widget child;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  /// Makes the card a button.
  final VoidCallback? onPressed;

  /// Replaces the content's semantics when set.
  final String? semanticsLabel;

  /// Optional superellipse corner radius override.
  final double? borderRadius;

  /// Optional rendering tier policy override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// Whether to emit a selection haptic.
  final bool enableHaptics;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final double radius = borderRadius ?? theme.radii.card;
    Widget content = Padding(padding: padding, child: child);
    if (onPressed != null) {
      content = GlassPressable(
        onPressed: onPressed,
        semanticsLabel: semanticsLabel,
        radius: radius,
        enableHaptics: enableHaptics,
        child: content,
      );
    } else if (semanticsLabel != null) {
      content = Semantics(
        container: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: content,
      );
    }
    return GlassPlate(radius: radius, tierPolicy: tierPolicy, spec: spec, child: content);
  }
}
