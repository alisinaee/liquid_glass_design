import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

void main() {
  group('SuperellipsePath', () {
    test('builds non-empty path containing interior and excluding far corner',
        () {
      const Rect rect = Rect.fromLTWH(0, 0, 200, 120);
      final Path path = SuperellipsePath.build(
        rect,
        radius: 36,
      );
      expect(path.contains(const Offset(100, 60)), isTrue);
      expect(path.contains(const Offset(1, 1)), isFalse);
      expect(path.getBounds().width, closeTo(200, 1.0));
      expect(path.getBounds().height, closeTo(120, 1.0));
    });

    test('handles empty rects, zero radius, and circular exponent', () {
      expect(
        SuperellipsePath.build(Rect.zero, radius: 12).getBounds(),
        Rect.zero,
      );
      expect(
        SuperellipsePath.build(const Rect.fromLTWH(0, 0, 80, 80), radius: 0)
            .contains(const Offset(1, 1)),
        isTrue,
      );
      final Path circular = SuperellipsePath.build(
        const Rect.fromLTWH(0, 0, 100, 100),
        radius: 25,
        cornerExponent: 2.0,
      );
      expect(circular.contains(const Offset(50, 50)), isTrue);
      expect(circular.contains(const Offset(2, 2)), isFalse);
    });

    test('signedDistance is negative inside, zero on edge, positive outside',
        () {
      const Size half = Size(100, 60);
      expect(
        SuperellipsePath.signedDistance(Offset.zero, half, radius: 24),
        lessThan(0.0),
      );
      expect(
        SuperellipsePath.signedDistance(
          const Offset(100, 0),
          half,
          radius: 24,
        ),
        closeTo(0.0, 1e-4),
      );
      expect(
        SuperellipsePath.signedDistance(
          const Offset(120, 0),
          half,
          radius: 24,
        ),
        greaterThan(0.0),
      );
    });
  });

  group('SuperellipseBorder', () {
    test('supports copyWith, scale, lerpFrom, lerpTo, equality, and hashCode',
        () {
      const SuperellipseBorder a = SuperellipseBorder(
        radius: 20,
        cornerExponent: 4.0,
        side: BorderSide(),
      );
      const SuperellipseBorder b = SuperellipseBorder(
        radius: 40,
        cornerExponent: 6.0,
        side: BorderSide(width: 3.0),
      );

      expect(a, a.copyWith());
      expect(a.hashCode, a.copyWith().hashCode);

      final SuperellipseBorder scaled = a.scale(2.0) as SuperellipseBorder;
      expect(scaled.radius, 40.0);
      expect(scaled.side.width, 2.0);

      final SuperellipseBorder fromMid =
          b.lerpFrom(a, 0.5)! as SuperellipseBorder;
      expect(fromMid.radius, closeTo(30.0, 1e-6));
      expect(fromMid.cornerExponent, closeTo(5.0, 1e-6));
      expect(fromMid.side.width, closeTo(2.0, 1e-6));

      final SuperellipseBorder toMid = a.lerpTo(b, 0.5)! as SuperellipseBorder;
      expect(toMid, fromMid);
    });
  });
}
