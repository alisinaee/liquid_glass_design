import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../engine/glass_tilt.dart';
import '../geometry/glass_shape.dart';
import '../tokens/apple_colors.dart';
import '../tokens/apple_theme.dart';
import 'glass_alert.dart' show GlassActionRole;

/// Visual treatment variant for [GlassButton].
enum GlassButtonVariant {
  /// High-emphasis filled glass button using the accent color.
  prominent,

  /// Standard neutral translucent glass button.
  regular,

  /// Softly tinted accent glass button.
  tinted,

  /// Circular or compact icon-only glass button.
  icon,
}

/// Size of a [GlassButton], SwiftUI's `controlSize`.
enum GlassControlSize {
  /// Smallest. Touches count on 44 px around it.
  mini,

  /// Small. Touches count on 44 px around it.
  small,

  /// The usual size.
  regular,

  /// Large, for the main action of a screen.
  large,

  /// Largest.
  extraLarge,
}

/// Outline of a [GlassButton], SwiftUI's `buttonBorderShape`.
enum GlassButtonShape {
  /// A rounded rectangle, a capsule for [GlassButtonVariant.icon].
  automatic,

  /// Round ends.
  capsule,

  /// Rounded corners.
  roundedRectangle,

  /// A circle around the content.
  circle,
}

/// Apple HIG Liquid Glass button supporting hover, focus, haptics, and
/// spring-like press feedback across all 3 rendering tiers.
class GlassButton extends StatefulWidget {
  /// Creates a [GlassButton].
  const GlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = GlassButtonVariant.regular,
    this.controlSize = GlassControlSize.regular,
    this.shape = GlassButtonShape.automatic,
    this.role = GlassActionRole.normal,
    this.accentColor,
    this.padding,
    this.borderRadius,
    this.tierPolicy,
    this.spec,
    this.semanticsLabel,
    this.focusNode,
    this.enableHaptics = true,
    this.tilt,
  });

  /// Callback invoked when activated; `null` renders the button disabled.
  final VoidCallback? onPressed;

  /// Content displayed inside the button.
  final Widget child;

  /// Button emphasis style.
  final GlassButtonVariant variant;

  /// How large it is.
  final GlassControlSize controlSize;

  /// Its outline. [borderRadius] wins over the radius of it.
  final GlassButtonShape shape;

  /// [GlassActionRole.destructive] draws it in red, SwiftUI's `ButtonRole.destructive`.
  final GlassActionRole role;

  /// Optional override accent color for `prominent` and `tinted` variants.
  final Color? accentColor;

  /// Optional internal padding override.
  final EdgeInsetsGeometry? padding;

  /// Optional superellipse corner radius override.
  final double? borderRadius;

  /// Optional rendering tier override.
  final GlassTierPolicy? tierPolicy;

  /// Optional optical glass specification override.
  final GlassOpticalSpec? spec;

  /// Accessibility label exposed to screen readers.
  final String? semanticsLabel;

  /// Optional external [FocusNode].
  final FocusNode? focusNode;

  /// Whether to emit a subtle light-impact haptic tick on tap.
  final bool enableHaptics;

  /// Turns it in space under the pointer, see `GlassSurface.tilt`. Not while disabled.
  final GlassTilt? tilt;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  void _handlePress() {
    if (widget.onPressed == null) {
      return;
    }
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final AppleColorScheme colors = theme.colors;
    final bool enabled = widget.onPressed != null;
    // Deep enough for white text on the filled button (4.5:1).
    final bool destructive = widget.role == GlassActionRole.destructive;
    final Color accent =
        widget.accentColor ?? (destructive ? const Color(0xFFC4231A) : const Color(0xFF0066D6));

    final bool isIcon = widget.variant == GlassButtonVariant.icon;
    final bool circle = widget.shape == GlassButtonShape.circle;
    final double radius =
        widget.borderRadius ??
        switch (widget.shape) {
          GlassButtonShape.automatic => isIcon ? theme.radii.pill : theme.radii.tap,
          GlassButtonShape.capsule || GlassButtonShape.circle => theme.radii.pill,
          GlassButtonShape.roundedRectangle => theme.radii.tap,
        };
    final GlassControlSize size = widget.controlSize;
    final EdgeInsetsGeometry resolvedPadding =
        widget.padding ??
        (isIcon
            ? EdgeInsets.all(switch (size) {
                GlassControlSize.mini => 4.0,
                GlassControlSize.small => 7.0,
                GlassControlSize.regular => 10.0,
                GlassControlSize.large => 14.0,
                GlassControlSize.extraLarge => 18.0,
              })
            : switch (size) {
                GlassControlSize.mini => const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                GlassControlSize.small => const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                GlassControlSize.regular => const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                GlassControlSize.large => const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                GlassControlSize.extraLarge => const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 19,
                ),
              });
    final TextStyle textStyle = switch (size) {
      GlassControlSize.mini => theme.typography.caption1,
      GlassControlSize.small => theme.typography.footnote,
      GlassControlSize.regular || GlassControlSize.large => theme.typography.subheadline,
      GlassControlSize.extraLarge => theme.typography.headline,
    };
    final double iconSize = switch (size) {
      GlassControlSize.mini => 13.0,
      GlassControlSize.small => 15.0,
      GlassControlSize.regular => isIcon ? 18.0 : 17.0,
      GlassControlSize.large => 20.0,
      GlassControlSize.extraLarge => 22.0,
    };
    final bool small = size == GlassControlSize.mini || size == GlassControlSize.small;

    final GlassOpticalSpec baseSpec = widget.spec ?? theme.glass;
    final GlassOpticalSpec effectiveSpec = switch (widget.variant) {
      GlassButtonVariant.prominent => baseSpec.copyWith(
        rimStrength: baseSpec.rimStrength * 1.15,
        gloss: baseSpec.gloss + 0.08,
      ),
      GlassButtonVariant.tinted => baseSpec.copyWith(blurSigma: baseSpec.blurSigma * 0.9),
      GlassButtonVariant.regular || GlassButtonVariant.icon => baseSpec,
    };

    final Color overlayFill = switch (widget.variant) {
      GlassButtonVariant.prominent => accent.withValues(alpha: 0.94),
      GlassButtonVariant.tinted => accent.withValues(alpha: 0.18),
      GlassButtonVariant.regular || GlassButtonVariant.icon => const Color(0x00000000),
    };

    Color foreground = switch (widget.variant) {
      GlassButtonVariant.prominent => const Color(0xFFFFFFFF),
      GlassButtonVariant.tinted =>
        widget.accentColor == null || colors.brightness == Brightness.light
            ? (colors.brightness == Brightness.dark
                  ? const Color(0xFF9BDCFF)
                  : const Color(0xFF004A99))
            : accent,
      GlassButtonVariant.regular || GlassButtonVariant.icon => colors.label,
    };
    if (destructive && widget.variant != GlassButtonVariant.prominent) {
      foreground = colors.coral.line;
    }

    Widget styledChild = DefaultTextStyle.merge(
      style: textStyle.copyWith(fontWeight: FontWeight.w600, color: foreground),
      child: IconTheme.merge(
        data: IconThemeData(color: foreground, size: iconSize),
        child: ColoredBox(
          color: overlayFill,
          child: Padding(
            padding: resolvedPadding,
            // With its padding, an icon button is then at least 44 px: a finger's width.
            child: ConstrainedBox(
              constraints: isIcon && widget.padding == null && !small
                  ? const BoxConstraints(minWidth: 24.0, minHeight: 24.0)
                  : const BoxConstraints(),
              child: Center(
                widthFactor: 1.0,
                heightFactor: 1.0,
                // A label of its own replaces what the content would say.
                child: ExcludeSemantics(
                  excluding: widget.semanticsLabel != null,
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (circle) styledChild = GlassSquare(child: styledChild);

    Widget surface = GlassSurface(
      spec: effectiveSpec,
      tilt: enabled ? widget.tilt : null,
      tierPolicy: widget.tierPolicy,
      borderRadius: radius,
      cornerExponent: circle ? 2.0 : 5.0,
      interactive: enabled,
      hoverScale: enabled ? 0.025 : 0.0,
      hoverGlow: enabled ? 0.16 : 0.0,
      onPressed: enabled ? _handlePress : null,
      semanticsLabel: widget.semanticsLabel,
      focusNode: widget.focusNode,
      child: styledChild,
    );

    if (small) {
      // The glass is small, the room for a finger is not.
      surface = GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: enabled ? _handlePress : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44.0, minHeight: 44.0),
          child: Center(widthFactor: 1.0, heightFactor: 1.0, child: surface),
        ),
      );
    }

    if (!enabled) {
      return Semantics(
        button: true,
        enabled: false,
        label: widget.semanticsLabel,
        excludeSemantics: widget.semanticsLabel != null,
        child: AbsorbPointer(child: Opacity(opacity: 0.45, child: surface)),
      );
    }

    // One button to a screen reader, not one for each layer of it.
    return MergeSemantics(child: surface);
  }
}
