import 'package:flutter/foundation.dart';

/// Rendering backend selected by [GlassSurface] and [GlassLayerGroup].
enum GlassRendererTier {
  /// The glass shader reads the live screen behind it. Needs Impeller.
  impellerShader,

  /// The same shader looks at a picture of the `GlassScene` around it. This is how glass bends
  /// light on the web and wherever Flutter draws with Skia.
  sceneShader,

  /// A backdrop blur with a tint and a painted rim. Used without Impeller and without a
  /// `GlassScene`, and until the shader has loaded.
  fastFallback,

  /// A solid surface with a clear border, for high contrast and low power.
  accessible,
}

/// Strategy for selecting a [GlassRendererTier] at runtime.
@immutable
class GlassTierPolicy {
  /// Creates a [GlassTierPolicy].
  const GlassTierPolicy({
    this.forcedTier,
    this.lowPowerMode = false,
    this.respectAccessibility = true,
  });

  /// Explicit tier override (for inspectors, demos, or tests).
  final GlassRendererTier? forcedTier;

  /// When `true`, selects [GlassRendererTier.accessible] automatically.
  final bool lowPowerMode;

  /// When `true`, downgrades to [GlassRendererTier.accessible] under high
  /// contrast or reduced transparency preferences.
  final bool respectAccessibility;

  /// Resolves the effective [GlassRendererTier] for the given runtime
  /// capabilities and accessibility signals.
  GlassRendererTier resolve({
    required bool impellerAvailable,
    required bool shaderLoaded,
    required bool highContrast,
    required bool reduceMotion,
    required bool reduceTransparency,
    bool sceneAvailable = false,
  }) {
    if (forcedTier != null) {
      return forcedTier!;
    }
    if (lowPowerMode) {
      return GlassRendererTier.accessible;
    }
    if (respectAccessibility && (highContrast || reduceTransparency)) {
      return GlassRendererTier.accessible;
    }
    if (impellerAvailable && shaderLoaded) {
      return GlassRendererTier.impellerShader;
    }
    if (sceneAvailable && shaderLoaded) {
      return GlassRendererTier.sceneShader;
    }
    return GlassRendererTier.fastFallback;
  }

  /// Returns a copy with selectively overridden fields.
  GlassTierPolicy copyWith({
    GlassRendererTier? forcedTier,
    bool clearForcedTier = false,
    bool? lowPowerMode,
    bool? respectAccessibility,
  }) =>
      GlassTierPolicy(
        forcedTier: clearForcedTier ? null : (forcedTier ?? this.forcedTier),
        lowPowerMode: lowPowerMode ?? this.lowPowerMode,
        respectAccessibility: respectAccessibility ?? this.respectAccessibility,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is GlassTierPolicy &&
        other.forcedTier == forcedTier &&
        other.lowPowerMode == lowPowerMode &&
        other.respectAccessibility == respectAccessibility;
  }

  @override
  int get hashCode => Object.hash(
        forcedTier,
        lowPowerMode,
        respectAccessibility,
      );

  @override
  String toString() =>
      'GlassTierPolicy(forcedTier: $forcedTier, lowPowerMode: $lowPowerMode, '
      'respectAccessibility: $respectAccessibility)';
}
