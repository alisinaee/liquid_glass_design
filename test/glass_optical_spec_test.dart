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
  });
}
