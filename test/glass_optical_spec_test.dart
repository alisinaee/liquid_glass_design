import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

void main() {
  group('GlassOpticalSpec', () {
    test('named presets match documented baseline optical parameters', () {
      expect(GlassOpticalSpec.resWebDefault.blurSigma, 8.5);
      expect(GlassOpticalSpec.resWebDefault.edgeWidth, 34.0);
      expect(GlassOpticalSpec.resWebDefault.tint, -0.70);
      expect(GlassOpticalSpec.resWebDefault.cornerExponent, 5.0);

      expect(GlassOpticalSpec.iosRegular.blurSigma, 26.0);
      expect(GlassOpticalSpec.iosRegular.tint, 0.0);

      expect(GlassOpticalSpec.iosClear.blurSigma, 3.0);
      expect(GlassOpticalSpec.iosClear.prism, 0.60);

      expect(GlassOpticalSpec.frosted.blurSigma, 36.0);
      expect(GlassOpticalSpec.droplet.zoom, 1.3);
      expect(GlassOpticalSpec.droplet.bulge, 0.80);
    });

    test('copyWith, equality, and hashCode behave consistently', () {
      final GlassOpticalSpec modified = GlassOpticalSpec.resWebDefault.copyWith(
        blurSigma: 20.0,
        prism: 0.25,
      );
      expect(modified.blurSigma, 20.0);
      expect(modified.prism, 0.25);
      expect(modified.edgeWidth, GlassOpticalSpec.resWebDefault.edgeWidth);
      expect(modified == GlassOpticalSpec.resWebDefault, isFalse);

      final GlassOpticalSpec same = GlassOpticalSpec.resWebDefault.copyWith(
        blurSigma: 20.0,
        prism: 0.25,
      );
      expect(modified, same);
      expect(modified.hashCode, same.hashCode);
    });

    test('lerp interpolates smoothly between endpoints', () {
      final GlassOpticalSpec mid = GlassOpticalSpec.lerp(
        GlassOpticalSpec.iosClear,
        GlassOpticalSpec.frosted,
        0.5,
      );
      expect(mid.blurSigma, closeTo(19.5, 1e-6));
      expect(mid.prism, closeTo(0.425, 1e-6));
      expect(mid.gloss, closeTo(0.17, 1e-6));
    });

    test('toShaderUniforms emits 36 custom floats matching shader layout', () {
      final List<double> uniforms = GlassOpticalSpec.iosClear.toShaderUniforms(
        size: const Size(400, 200),
        cornerRadius: 32.0,
        pointerPosition: const Offset(120, 80),
        glowStrength: 0.4,
        hoverLens: 10.0,
        devicePixelRatio: 2.0,
      );
      // Indices 2..37 in shaders/liquid_glass.frag -> 36 floats.
      expect(uniforms.length, 36);
      // uCenter
      expect(uniforms[0], 200.0);
      expect(uniforms[1], 100.0);
      // uHalfSize
      expect(uniforms[2], 200.0);
      expect(uniforms[3], 100.0);
      // uShape (cornerRadius, cornerExponent, edgeWidth, edgeBend)
      expect(uniforms[4], 32.0);
      expect(uniforms[5], 5.0);
      expect(uniforms[6], 34.0);
      expect(uniforms[7], 80.0);
      // uTouch (hoverLens, devicePixelRatio, blurSigma, rimBlurSigma)
      expect(uniforms[32], 10.0);
      expect(uniforms[33], 2.0);
      expect(uniforms[34], 3.0);
      expect(uniforms[35], 0.5);
    });
  });
}
