import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

/// How one plane lies in another when seen in perspective: a 3 by 3 matrix. Internal.
@immutable
class GlassHomography {
  /// Creates a homography from its rows.
  const GlassHomography(this.a, this.b, this.c, this.d, this.e, this.f, this.g, this.h, this.i);

  /// What [m] does to the plane at `z = 0`.
  factory GlassHomography.of(Matrix4 m) {
    final Float64List s = m.storage;
    return GlassHomography(s[0], s[4], s[12], s[1], s[5], s[13], s[3], s[7], s[15]);
  }

  /// Whether [m] shows that plane in perspective.
  static bool perspectiveIn(Matrix4 m) => m.storage[3].abs() > 1e-9 || m.storage[7].abs() > 1e-9;

  /// The rows.
  final double a, b, c, d, e, f, g, h, i;

  /// Where [p] lies in the other plane.
  Offset at(Offset p) {
    final double w = g * p.dx + h * p.dy + i;
    return Offset((a * p.dx + b * p.dy + c) / w, (d * p.dx + e * p.dy + f) / w);
  }

  /// How many times bigger things are in the other plane, around [p].
  double scaleAt(Offset p) {
    final Offset o = at(p);
    final Offset x = at(p + const Offset(0.5, 0)) - o;
    final Offset y = at(p + const Offset(0, 0.5)) - o;
    return 2 * math.sqrt((x.dx * y.dy - x.dy * y.dx).abs());
  }

  /// This after [o].
  GlassHomography operator *(GlassHomography o) => GlassHomography(
    a * o.a + b * o.d + c * o.g,
    a * o.b + b * o.e + c * o.h,
    a * o.c + b * o.f + c * o.i,
    d * o.a + e * o.d + f * o.g,
    d * o.b + e * o.e + f * o.h,
    d * o.c + e * o.f + f * o.i,
    g * o.a + h * o.d + i * o.g,
    g * o.b + h * o.e + i * o.h,
    g * o.c + h * o.f + i * o.i,
  );

  /// The way back. All zeros but one if there is none.
  GlassHomography get inverse {
    final double x = e * i - f * h;
    final double y = f * g - d * i;
    final double z = d * h - e * g;
    final double det = a * x + b * y + c * z;
    if (det.abs() < 1e-12) return const GlassHomography(0, 0, 0, 0, 0, 0, 0, 0, 1);
    final double k = 1 / det;
    return GlassHomography(
      x * k,
      (c * h - b * i) * k,
      (b * f - c * e) * k,
      y * k,
      (a * i - c * g) * k,
      (c * d - a * f) * k,
      z * k,
      (b * g - a * h) * k,
      (a * e - b * d) * k,
    );
  }

  /// The plane moved by [o] first.
  static GlassHomography move(Offset o) => GlassHomography(1, 0, o.dx, 0, 1, o.dy, 0, 0, 1);

  /// The other plane [k] times bigger, with its origin moved to [from].
  GlassHomography into(double k, [Offset from = Offset.zero]) =>
      GlassHomography(k, 0, -from.dx, 0, k, -from.dy, 0, 0, 1) * this;

  /// The three rows, each as four values for a `vec4`.
  List<double> get rows => <double>[a, b, c, 0, d, e, f, 0, g, h, i, 0];
}
