import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// Builds continuous superellipse (squircle) [Path] geometries.
///
/// A [cornerExponent] of `2.0` produces a standard circular arc, while `5.0`
/// matches the continuous curvature used by modern Apple surfaces.
abstract final class SuperellipsePath {
  /// Number of line segments sampled per rounded corner quadrant.
  static const int defaultCornerSegments = 24;

  /// The corner that looks as round as a circle of [radius].
  ///
  /// A smoother corner has to start earlier to look as round, so it is bigger than [radius].
  /// Where a side of half length [half] has no room for that, it gets rounder instead: a pill
  /// ends in exact half circles.
  static ({double size, double exponent}) corner(double radius, double exponent, double half) {
    final double r = math.min(radius, half);
    if (r < 0.5) return (size: math.min(0.5, half), exponent: 2);
    final double n = exponent.clamp(2.0, 12.0);
    final double size = 0.29289 * r / (1 - math.pow(2, -1 / n));
    if (size <= half) return (size: size, exponent: n);
    return (size: half, exponent: -math.ln2 / math.log(1 - 0.29289 * r / half));
  }

  /// Builds a closed superellipse [Path] spanning [rect] with uniform [radius].
  static Path build(
    Rect rect, {
    required double radius,
    double cornerExponent = 5.0,
    int cornerSegments = defaultCornerSegments,
  }) {
    if (rect.isEmpty) {
      return Path();
    }
    final double maxRadius = math.min(rect.width, rect.height) * 0.5;
    if (radius <= 0.0) {
      return Path()..addRect(rect);
    }
    return fromCorner(rect, corner(radius, cornerExponent, maxRadius), cornerSegments: cornerSegments);
  }

  /// Builds the outline of [rect] with corners that [corner] has worked out.
  static Path fromCorner(
    Rect rect,
    ({double size, double exponent}) corner, {
    int cornerSegments = defaultCornerSegments,
  }) {
    final double r = corner.size;
    final double n = corner.exponent;
    // Standard circular shortcut for fast exact arcs.
    if ((n - 2.0).abs() < 1e-3) {
      return Path()
        ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(r)));
    }

    final double exponent = 2.0 / n;
    final int segments = cornerSegments.clamp(4, 64);
    final Path path = Path();

    final double left = rect.left;
    final double top = rect.top;
    final double right = rect.right;
    final double bottom = rect.bottom;

    // Helper mapping quadrant angle t in [0, pi/2] to normalized superellipse
    // coordinates (cos^(2/n)(t), sin^(2/n)(t)).
    Offset cornerPoint(double t) {
      final double ct = math.cos(t).clamp(0.0, 1.0);
      final double st = math.sin(t).clamp(0.0, 1.0);
      return Offset(
        math.pow(ct, exponent).toDouble() * r,
        math.pow(st, exponent).toDouble() * r,
      );
    }

    // Start at top-right edge entering top-right corner.
    path.moveTo(right - r, top);

    // Top-right corner: t from pi/2 -> 0 (cx = right - r, cy = top + r).
    for (int i = 1; i <= segments; i++) {
      final double t = (math.pi * 0.5) * (1.0 - i / segments);
      final Offset p = cornerPoint(t);
      path.lineTo(right - r + p.dx, top + r - p.dy);
    }

    // Right edge to bottom-right corner.
    path.lineTo(right, bottom - r);

    // Bottom-right corner: t from 0 -> pi/2 (cx = right - r, cy = bottom - r).
    for (int i = 1; i <= segments; i++) {
      final double t = (math.pi * 0.5) * (i / segments);
      final Offset p = cornerPoint(t);
      path.lineTo(right - r + p.dx, bottom - r + p.dy);
    }

    // Bottom edge to bottom-left corner.
    path.lineTo(left + r, bottom);

    // Bottom-left corner: t from pi/2 -> 0 (cx = left + r, cy = bottom - r).
    for (int i = 1; i <= segments; i++) {
      final double t = (math.pi * 0.5) * (1.0 - i / segments);
      final Offset p = cornerPoint(t);
      path.lineTo(left + r - p.dx, bottom - r + p.dy);
    }

    // Left edge to top-left corner.
    path.lineTo(left, top + r);

    // Top-left corner: t from 0 -> pi/2 (cx = left + r, cy = top + r).
    for (int i = 1; i <= segments; i++) {
      final double t = (math.pi * 0.5) * (i / segments);
      final Offset p = cornerPoint(t);
      path.lineTo(left + r - p.dx, top + r - p.dy);
    }

    path.close();
    return path;
  }

  /// Evaluates the signed distance from [point] to a centered superellipse box
  /// with [halfSize], corner [radius], and [cornerExponent].
  ///
  /// Returns negative values inside the shape and positive values outside.
  static double signedDistance(
    Offset point,
    Size halfSize, {
    required double radius,
    double cornerExponent = 5.0,
  }) {
    final ({double size, double exponent}) c =
        corner(radius, cornerExponent, math.min(halfSize.width, halfSize.height));
    final double clampedR = radius <= 0 ? 0 : c.size;
    final double qx = point.dx.abs() - halfSize.width + clampedR;
    final double qy = point.dy.abs() - halfSize.height + clampedR;
    if (qx <= 0.0 || qy <= 0.0) {
      return math.max(qx, qy) - clampedR;
    }
    final double n = c.exponent;
    final double l = math
        .pow(
          math.pow(qx, n).toDouble() + math.pow(qy, n).toDouble(),
          1.0 / n,
        )
        .toDouble();
    final double gx = math.pow(qx / l, n - 1.0).toDouble();
    final double gy = math.pow(qy / l, n - 1.0).toDouble();
    final double k = math.sqrt(gx * gx + gy * gy);
    return (l - clampedR) / math.max(k, 1e-6);
  }
}

/// An [OutlinedBorder] shaped as a continuous superellipse (squircle).
class SuperellipseBorder extends OutlinedBorder {
  /// Creates a [SuperellipseBorder] with the given corner [radius],
  /// [cornerExponent], and optional border [side].
  const SuperellipseBorder({
    this.radius = 38.0,
    this.cornerExponent = 5.0,
    super.side = BorderSide.none,
  });

  /// Corner radius in logical pixels.
  final double radius;

  /// Superellipse curvature exponent (`2.0` = circular, `5.0` = squircle).
  final double cornerExponent;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  ShapeBorder scale(double t) => SuperellipseBorder(
        radius: radius * t,
        cornerExponent: cornerExponent,
        side: side.scale(t),
      );

  @override
  SuperellipseBorder copyWith({
    BorderSide? side,
    double? radius,
    double? cornerExponent,
  }) =>
      SuperellipseBorder(
        side: side ?? this.side,
        radius: radius ?? this.radius,
        cornerExponent: cornerExponent ?? this.cornerExponent,
      );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is SuperellipseBorder) {
      return SuperellipseBorder(
        radius: lerpDoubleValue(a.radius, radius, t),
        cornerExponent: lerpDoubleValue(a.cornerExponent, cornerExponent, t),
        side: BorderSide.lerp(a.side, side, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is SuperellipseBorder) {
      return SuperellipseBorder(
        radius: lerpDoubleValue(radius, b.radius, t),
        cornerExponent: lerpDoubleValue(cornerExponent, b.cornerExponent, t),
        side: BorderSide.lerp(side, b.side, t),
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final double inset = side.strokeInset;
    final Rect inner = rect.deflate(inset);
    return SuperellipsePath.build(
      inner,
      radius: math.max(0.0, radius - inset),
      cornerExponent: cornerExponent,
    );
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      SuperellipsePath.build(
        rect,
        radius: radius,
        cornerExponent: cornerExponent,
      );

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side == BorderSide.none || side.width <= 0.0) {
      return;
    }
    final double halfStroke = side.strokeOffset * 0.5;
    final Rect adjusted = rect.inflate(halfStroke);
    final Path path = SuperellipsePath.build(
      adjusted,
      radius: math.max(0.0, radius + halfStroke),
      cornerExponent: cornerExponent,
    );
    canvas.drawPath(path, side.toPaint());
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is SuperellipseBorder &&
        other.radius == radius &&
        other.cornerExponent == cornerExponent &&
        other.side == side;
  }

  @override
  int get hashCode => Object.hash(radius, cornerExponent, side);

  @override
  String toString() =>
      'SuperellipseBorder(radius: $radius, cornerExponent: $cornerExponent, side: $side)';

  /// Linearly interpolates between two finite doubles.
  static double lerpDoubleValue(double a, double b, double t) =>
      a + (b - a) * t;
}
