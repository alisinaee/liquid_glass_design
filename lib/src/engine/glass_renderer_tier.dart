import 'package:flutter/foundation.dart';

/// Rendering backend selected by [GlassSurface] and [GlassLayerGroup].
enum GlassRendererTier {
  /// Tier 1: Real-time `ImageFilter.shader` superellipse SDF refraction,
  /// bevel reflection, directional specular rim, and bounded dispersion.
  impellerShader,

  /// Tier 2: GPU-light `BackdropFilter` blur paired with a procedural specular
  /// rim highlight and tint overlay for Skia, Web, Windows, and Linux.
  fastFallback,

  /// Tier 3: Zero-blur, high-contrast semantic Apple surface with crisp
  /// hairline border for accessibility and low-power modes.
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
    this.preferShaderOnWeb = false,
  });

  /// Explicit tier override (for inspectors, demos, or tests).
  final GlassRendererTier? forcedTier;

  /// When `true`, selects [GlassRendererTier.accessible] automatically.
  final bool lowPowerMode;

  /// When `true`, downgrades to [GlassRendererTier.accessible] under high
  /// contrast or reduced transparency preferences.
  final bool respectAccessibility;

  /// Opt-in flag to allow Tier 1 shader rendering on web targets.
  final bool preferShaderOnWeb;

  /// Resolves the effective [GlassRendererTier] for the given runtime
  /// capabilities and accessibility signals.
  GlassRendererTier resolve({
    required bool impellerAvailable,
    required bool shaderLoaded,
    required bool highContrast,
    required bool reduceMotion,
    required bool reduceTransparency,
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
    if (impellerAvailable && shaderLoaded && (!kIsWeb || preferShaderOnWeb)) {
      return GlassRendererTier.impellerShader;
    }
    return GlassRendererTier.fastFallback;
  }

  /// Returns a copy with selectively overridden fields.
  GlassTierPolicy copyWith({
    GlassRendererTier? forcedTier,
    bool clearForcedTier = false,
    bool? lowPowerMode,
    bool? respectAccessibility,
    bool? preferShaderOnWeb,
  }) =>
      GlassTierPolicy(
        forcedTier: clearForcedTier ? null : (forcedTier ?? this.forcedTier),
        lowPowerMode: lowPowerMode ?? this.lowPowerMode,
        respectAccessibility: respectAccessibility ?? this.respectAccessibility,
        preferShaderOnWeb: preferShaderOnWeb ?? this.preferShaderOnWeb,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is GlassTierPolicy &&
        other.forcedTier == forcedTier &&
        other.lowPowerMode == lowPowerMode &&
        other.respectAccessibility == respectAccessibility &&
        other.preferShaderOnWeb == preferShaderOnWeb;
  }

  @override
  int get hashCode => Object.hash(
        forcedTier,
        lowPowerMode,
        respectAccessibility,
        preferShaderOnWeb,
      );

  @override
  String toString() =>
      'GlassTierPolicy(forcedTier: $forcedTier, lowPowerMode: $lowPowerMode, '
      'respectAccessibility: $respectAccessibility, '
      'preferShaderOnWeb: $preferShaderOnWeb)';
}
