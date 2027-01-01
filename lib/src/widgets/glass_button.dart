import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import '../engine/glass_surface.dart';
import '../tokens/apple_colors.dart';
import '../tokens/apple_theme.dart';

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

/// Apple HIG Liquid Glass button supporting hover, focus, haptics, and
/// spring-like press feedback across all 3 rendering tiers.
class GlassButton extends StatefulWidget {
  /// Creates a [GlassButton].
  const GlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = GlassButtonVariant.regular,
    this.accentColor,
    this.padding,
    this.borderRadius,
    this.tierPolicy,
    this.spec,
    this.semanticsLabel,
    this.focusNode,
    this.enableHaptics = true,
  });

  /// Callback invoked when activated; `null` renders the button disabled.
  final VoidCallback? onPressed;

  /// Content displayed inside the button.
  final Widget child;

  /// Button emphasis style.
  final GlassButtonVariant variant;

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
    final Color accent = widget.accentColor ?? const Color(0xFF0066D6);

    final bool isIcon = widget.variant == GlassButtonVariant.icon;
    final double radius = widget.borderRadius ?? (isIcon ? theme.radii.pill : theme.radii.tap);
    final EdgeInsetsGeometry resolvedPadding =
        widget.padding ??
        (isIcon
            ? const EdgeInsets.all(10.0)
            : const EdgeInsets.symmetric(horizontal: 18.0, vertical: 11.0));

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

    final Color foreground = switch (widget.variant) {
      GlassButtonVariant.prominent => const Color(0xFFFFFFFF),
      GlassButtonVariant.tinted =>
        widget.accentColor == null || colors.brightness == Brightness.light
            ? (colors.brightness == Brightness.dark
                  ? const Color(0xFF9BDCFF)
                  : const Color(0xFF004A99))
            : accent,
      GlassButtonVariant.regular || GlassButtonVariant.icon => colors.label,
    };

    final Widget styledChild = DefaultTextStyle.merge(
      style: theme.typography.subheadline.copyWith(fontWeight: FontWeight.w600, color: foreground),
      child: IconTheme.merge(
        data: IconThemeData(color: foreground, size: isIcon ? 18.0 : 17.0),
        child: ColoredBox(
          color: overlayFill,
          child: Padding(
            padding: resolvedPadding,
            // With its padding, an icon button is then at least 44 px: a finger's width.
            child: ConstrainedBox(
              constraints: isIcon && widget.padding == null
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

    final Widget surface = GlassSurface(
      spec: effectiveSpec,
      tierPolicy: widget.tierPolicy,
      borderRadius: radius,
      interactive: enabled,
      hoverScale: enabled ? 0.025 : 0.0,
      hoverGlow: enabled ? 0.16 : 0.0,
      onPressed: enabled ? _handlePress : null,
      semanticsLabel: widget.semanticsLabel,
      focusNode: widget.focusNode,
      child: styledChild,
    );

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
