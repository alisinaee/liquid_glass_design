import 'package:flutter/widgets.dart';

import '../engine/glass_optical_spec.dart';
import '../engine/glass_renderer_tier.dart';
import 'apple_colors.dart';
import 'apple_motion.dart';
import 'apple_spacing.dart';
import 'apple_typography.dart';

/// Complete Apple HIG design token bundle consumed by [AppleTheme].
@immutable
class AppleThemeData {
  /// Creates an [AppleThemeData] bundle.
  const AppleThemeData({
    required this.brightness,
    required this.colors,
    required this.typography,
    required this.spacing,
    required this.radii,
    required this.motion,
    required this.glass,
    required this.tierPolicy,
  });

  /// Light Apple HIG theme preset.
  factory AppleThemeData.light({
    GlassTierPolicy tierPolicy = const GlassTierPolicy(),
    String? fontFamily,
  }) =>
      AppleThemeData(
        brightness: Brightness.light,
        colors: AppleColorScheme.light,
        typography: AppleTypography.standard(
          fontFamily: fontFamily,
          color: AppleColorScheme.light.label,
        ),
        spacing: AppleSpacing.standard,
        radii: AppleRadii.standard,
        motion: AppleMotion.standard,
        glass: GlassOpticalSpec.iosRegular,
        tierPolicy: tierPolicy,
      );

  /// Dark Apple HIG theme preset.
  factory AppleThemeData.dark({
    GlassTierPolicy tierPolicy = const GlassTierPolicy(),
    String? fontFamily,
  }) =>
      AppleThemeData(
        brightness: Brightness.dark,
        colors: AppleColorScheme.dark,
        typography: AppleTypography.standard(
          fontFamily: fontFamily,
          color: AppleColorScheme.dark.label,
        ),
        spacing: AppleSpacing.standard,
        radii: AppleRadii.standard,
        motion: AppleMotion.standard,
        glass: GlassOpticalSpec.iosRegular.copyWith(tint: -0.35),
        tierPolicy: tierPolicy,
      );

  /// High-contrast dark Liquid Glass preset matching the flagship showcase.
  factory AppleThemeData.resWeb({
    GlassTierPolicy tierPolicy = const GlassTierPolicy(),
    String? fontFamily,
  }) =>
      AppleThemeData(
        brightness: Brightness.dark,
        colors: AppleColorScheme.resWeb,
        typography: AppleTypography.standard(
          fontFamily: fontFamily,
          color: AppleColorScheme.resWeb.label,
        ),
        spacing: AppleSpacing.standard,
        radii: AppleRadii.standard,
        motion: AppleMotion.standard,
        glass: GlassOpticalSpec.resWebDefault,
        tierPolicy: tierPolicy,
      );

  /// Brightness mode of the theme.
  final Brightness brightness;

  /// Semantic color scheme and badge accent pairs.
  final AppleColorScheme colors;

  /// SF-calibrated type scale.
  final AppleTypography typography;

  /// Layout spacing grid.
  final AppleSpacing spacing;

  /// Continuous superellipse radii scale.
  final AppleRadii radii;

  /// Analytical spring preset collection.
  final AppleMotion motion;

  /// Default optical glass material specification.
  final GlassOpticalSpec glass;

  /// Default rendering tier policy.
  final GlassTierPolicy tierPolicy;

  /// Convenience accessor equivalent to `AppleTheme.of(context)`.
  static AppleThemeData of(BuildContext context) => AppleTheme.of(context);

  /// Returns a copy with selectively replaced fields.
  AppleThemeData copyWith({
    Brightness? brightness,
    AppleColorScheme? colors,
    AppleTypography? typography,
    AppleSpacing? spacing,
    AppleRadii? radii,
    AppleMotion? motion,
    GlassOpticalSpec? glass,
    GlassTierPolicy? tierPolicy,
  }) =>
      AppleThemeData(
        brightness: brightness ?? this.brightness,
        colors: colors ?? this.colors,
        typography: typography ?? this.typography,
        spacing: spacing ?? this.spacing,
        radii: radii ?? this.radii,
        motion: motion ?? this.motion,
        glass: glass ?? this.glass,
        tierPolicy: tierPolicy ?? this.tierPolicy,
      );

  /// Linearly interpolates between two [AppleThemeData] themes.
  static AppleThemeData lerp(
    AppleThemeData a,
    AppleThemeData b,
    double t,
  ) =>
      AppleThemeData(
        brightness: t < 0.5 ? a.brightness : b.brightness,
        colors: AppleColorScheme.lerp(a.colors, b.colors, t),
        typography: AppleTypography.lerp(a.typography, b.typography, t),
        spacing: AppleSpacing.lerp(a.spacing, b.spacing, t),
        radii: AppleRadii.lerp(a.radii, b.radii, t),
        motion: AppleMotion.lerp(a.motion, b.motion, t),
        glass: GlassOpticalSpec.lerp(a.glass, b.glass, t),
        tierPolicy: t < 0.5 ? a.tierPolicy : b.tierPolicy,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppleThemeData &&
        other.brightness == brightness &&
        other.colors == colors &&
        other.typography == typography &&
        other.spacing == spacing &&
        other.radii == radii &&
        other.motion == motion &&
        other.glass == glass &&
        other.tierPolicy == tierPolicy;
  }

  @override
  int get hashCode => Object.hash(
        brightness,
        colors,
        typography,
        spacing,
        radii,
        motion,
        glass,
        tierPolicy,
      );
}

/// Provides an [AppleThemeData] instance to descendant widgets.
class AppleTheme extends InheritedTheme {
  /// Creates an [AppleTheme] wrapping [child] with [data].
  const AppleTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// Theme tokens exposed to descendants.
  final AppleThemeData data;

  /// Returns the nearest ancestor [AppleThemeData], or `null` if absent.
  static AppleThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppleTheme>()?.data;

  /// Returns the nearest ancestor [AppleThemeData], falling back to
  /// [AppleThemeData.dark] when no [AppleTheme] is present.
  static AppleThemeData of(BuildContext context) =>
      maybeOf(context) ?? AppleThemeData.dark();

  @override
  bool updateShouldNotify(AppleTheme oldWidget) => oldWidget.data != data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      AppleTheme(data: data, child: child);
}
