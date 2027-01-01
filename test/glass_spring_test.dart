import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

void main() {
  group('GlassSpring', () {
    test('critically damped spring converges monotonically without overshoot',
        () {
      final GlassSpring spring = GlassSpring(
        start: 0.0,
        end: 100.0,
        frequency: 2.5,
      );
      double prev = spring.x(0.0);
      for (int i = 1; i <= 120; i++) {
        final double t = i / 60.0;
        final double value = spring.x(t);
        expect(value, greaterThanOrEqualTo(prev - 1e-6));
        expect(value, lessThanOrEqualTo(100.0 + 1e-6));
        prev = value;
      }
      expect(spring.isDone(2.0), isTrue);
      expect(spring.x(2.0), closeTo(100.0, 1e-3));
    });

    test('underdamped spring overshoots target then settles', () {
      final GlassSpring spring = GlassSpring(
        start: 0.0,
        end: 1.0,
        frequency: 3.0,
        dampingRatio: 0.5,
      );
      double maxVal = 0.0;
      for (int i = 0; i <= 180; i++) {
        final double val = spring.x(i / 120.0);
        if (val > maxVal) {
          maxVal = val;
        }
      }
      expect(maxVal, greaterThan(1.05));
      expect(spring.isDone(2.0), isTrue);
    });

    test('overdamped spring converges smoothly without overshoot', () {
      final GlassSpring spring = GlassSpring(
        start: 10.0,
        end: 0.0,
        frequency: 2.0,
        dampingRatio: 1.5,
      );
      expect(spring.x(0.0), closeTo(10.0, 1e-6));
      expect(spring.x(0.5), inInclusiveRange(0.0, 10.0));
      expect(spring.x(3.0), closeTo(0.0, 1e-2));
    });

    test('analytical evaluation matches across 60Hz, 90Hz, 120Hz, 144Hz', () {
      final GlassSpring spring = GlassSpring(
        start: 0.0,
        end: 50.0,
        velocity: 12.0,
        frequency: 2.8,
        dampingRatio: 0.78,
      );
      final double ref = spring.x(0.5);
      // Stepping indices that land exactly on t = 0.5s for each refresh rate.
      expect(spring.x(30 / 60), closeTo(ref, 1e-12));
      expect(spring.x(45 / 90), closeTo(ref, 1e-12));
      expect(spring.x(60 / 120), closeTo(ref, 1e-12));
      expect(spring.x(72 / 144), closeTo(ref, 1e-12));
    });

    test('rubberBand is odd, monotonic, and asymptotically bounded by limit',
        () {
      expect(rubberBand(0.0, 48.0), 0.0);
      expect(rubberBand(20.0, 48.0), closeTo(-rubberBand(-20.0, 48.0), 1e-9));
      expect(rubberBand(10.0, 48.0), lessThan(rubberBand(40.0, 48.0)));
      expect(rubberBand(10000.0, 48.0), lessThan(48.0));
      expect(rubberBand(10000.0, 48.0), greaterThan(47.0));
    });
  });
}
