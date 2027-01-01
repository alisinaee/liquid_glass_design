import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

void main() {
  group('GlassTierPolicy', () {
    test('selects impellerShader when impeller and shader are ready', () {
      const GlassTierPolicy policy = GlassTierPolicy();
      expect(
        policy.resolve(
          impellerAvailable: true,
          shaderLoaded: true,
          highContrast: false,
          reduceMotion: false,
          reduceTransparency: false,
        ),
        GlassRendererTier.impellerShader,
      );
    });

    test('falls back to fastFallback when shader is not loaded', () {
      const GlassTierPolicy policy = GlassTierPolicy();
      expect(
        policy.resolve(
          impellerAvailable: true,
          shaderLoaded: false,
          highContrast: false,
          reduceMotion: false,
          reduceTransparency: false,
        ),
        GlassRendererTier.fastFallback,
      );
    });

    test('falls back to fastFallback when impeller is unavailable', () {
      const GlassTierPolicy policy = GlassTierPolicy();
      expect(
        policy.resolve(
          impellerAvailable: false,
          shaderLoaded: true,
          highContrast: false,
          reduceMotion: false,
          reduceTransparency: false,
        ),
        GlassRendererTier.fastFallback,
      );
    });

    test('downgrades to accessible on highContrast or reduceTransparency', () {
      const GlassTierPolicy policy = GlassTierPolicy();
      expect(
        policy.resolve(
          impellerAvailable: true,
          shaderLoaded: true,
          highContrast: true,
          reduceMotion: false,
          reduceTransparency: false,
        ),
        GlassRendererTier.accessible,
      );
      expect(
        policy.resolve(
          impellerAvailable: true,
          shaderLoaded: true,
          highContrast: false,
          reduceMotion: false,
          reduceTransparency: true,
        ),
        GlassRendererTier.accessible,
      );
    });

    test('ignores accessibility downgrade when respectAccessibility is false',
        () {
      const GlassTierPolicy policy =
          GlassTierPolicy(respectAccessibility: false);
      expect(
        policy.resolve(
          impellerAvailable: true,
          shaderLoaded: true,
          highContrast: true,
          reduceMotion: true,
          reduceTransparency: true,
        ),
        GlassRendererTier.impellerShader,
      );
    });

    test('selects accessible in lowPowerMode', () {
      const GlassTierPolicy policy = GlassTierPolicy(lowPowerMode: true);
      expect(
        policy.resolve(
          impellerAvailable: true,
          shaderLoaded: true,
          highContrast: false,
          reduceMotion: false,
          reduceTransparency: false,
        ),
        GlassRendererTier.accessible,
      );
    });

    test('forcedTier overrides all capability and accessibility signals', () {
      const GlassTierPolicy policy =
          GlassTierPolicy(forcedTier: GlassRendererTier.fastFallback);
      expect(
        policy.resolve(
          impellerAvailable: true,
          shaderLoaded: true,
          highContrast: true,
          reduceMotion: true,
          reduceTransparency: true,
        ),
        GlassRendererTier.fastFallback,
      );
    });

    test('supports copyWith, equality, and hashCode', () {
      const GlassTierPolicy base = GlassTierPolicy();
      final GlassTierPolicy forced =
          base.copyWith(forcedTier: GlassRendererTier.accessible);
      expect(forced.forcedTier, GlassRendererTier.accessible);
      expect(forced == base, isFalse);

      final GlassTierPolicy cleared = forced.copyWith(clearForcedTier: true);
      expect(cleared, base);
      expect(cleared.hashCode, base.hashCode);
    });
  });
}
