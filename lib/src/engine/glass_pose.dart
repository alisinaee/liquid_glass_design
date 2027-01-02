import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'glass_tilt.dart';

/// Where a piece of glass with a [GlassTilt] is in space in one frame. Internal.
@immutable
class GlassPose {
  const GlassPose._({
    required this.matrix,
    required this.centre,
    required this.eye,
    required this.normal,
    required this.maxSine,
    required this.activity,
    required this.raise,
    required this.glare,
  });

  /// The pose of glass that is [size] big with its middle at [centre], or `null` while it lies
  /// flat and unlit, which is drawn as glass without a tilt. [x] and [y] say where it turns to,
  /// about -1 to 1, [lift] and [push] how far it is lifted and pushed down, from 0 to 1. With
  /// [calm] it stays flat and only its light answers.
  static GlassPose? of({
    required GlassTilt tilt,
    required Size size,
    required Offset centre,
    required double x,
    required double y,
    required double lift,
    required double push,
    bool calm = false,
  }) {
    if (size.isEmpty ||
        x.abs() < 1e-4 && y.abs() < 1e-4 && lift.abs() < 1e-4 && push.abs() < 1e-4) {
      return null;
    }
    final double long = size.longestSide;
    final double most =
        tilt.maxAngle *
        math.pow(320 / long, 0.35).toDouble().clamp(0.5, 1.35) *
        math.pow(size.shortestSide / long, 0.25);
    final double ax = y.clamp(-1.5, 1.5) * most;
    final double ay = x.clamp(-1.5, 1.5) * most;
    final double sx = math.sin(ax), cx = math.cos(ax), sy = math.sin(ay), cy = math.cos(ay);
    final double activity = math.max(lift, math.sqrt(x * x + y * y)).clamp(0.0, 1.0);
    final double raise = calm ? 0 : lift - push;
    final double scale = calm ? 1 : 1 + tilt.lift * lift - tilt.press * push;
    // The eye never comes close to the glass, however large it is.
    final double far = tilt.perspective <= 0 ? 1e7 : math.max(1 / tilt.perspective, long * 2);
    Matrix4? matrix;
    Vector? eye;
    if (!calm) {
      final Matrix4 turn = Matrix4(
        cy,
        0,
        0,
        sy / far, //
        -sy * sx,
        cx,
        0,
        cy * sx / far,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        1,
      );
      matrix = Matrix4.translationValues(centre.dx, centre.dy, 0)
        ..multiply(turn)
        ..multiply(Matrix4.diagonal3Values(scale, scale, 1))
        ..multiply(Matrix4.translationValues(-centre.dx, -centre.dy, 0));
      final double k = far / scale;
      eye = (x: -sy * k, y: -cy * sx * k, z: cy * cx * k);
    }
    return GlassPose._(
      matrix: matrix ?? Matrix4.identity(),
      centre: centre,
      eye: eye,
      normal: Offset(sy * cx, sx),
      maxSine: math.max(math.sin(most), 1e-3),
      activity: activity,
      raise: raise.clamp(-1.0, 1.2),
      glare: tilt.glare * activity,
    );
  }

  /// From the flat glass to where it is seen, in the coordinates of its render box.
  final Matrix4 matrix;

  /// The middle of the flat glass.
  final Offset centre;

  /// Where the eye is as the glass sees it, from its middle. `null` while it does not turn.
  final Vector? eye;

  /// The part of the direction its face looks to that lies in the screen.
  final Offset normal;

  /// [normal] is about this long at the largest turn.
  final double maxSine;

  /// From 0, at rest, to 1, and how far it is lifted (or pushed down, below 0).
  final double activity, raise;

  /// How bright the reflection on its face is.
  final double glare;

  /// Towards the side that has come nearer, about 1 long at the largest turn.
  Offset get nearSide => -normal / maxSine;

  /// Where the light comes from as the turned glass sees it, when the lamp is at [lamp].
  Offset light(Offset lamp) {
    final Offset to = lamp - normal * 3.2;
    final double length = to.distance;
    return length < 1e-6 ? lamp : to * (lamp.distance / length);
  }

  /// Where the reflection of the [lamp] is on a face of [half] the size, from its middle.
  Offset glareAt(Offset lamp, Size half) {
    final Offset to = lamp * 0.55 - normal * 4.2;
    return Offset(to.dx * half.width, to.dy * half.height);
  }

  /// How content that floats [height] above the face is drawn on it, in the coordinates of the
  /// flat glass, so that it is seen where it would be. `null` while it lies on the face.
  Matrix4? above(double height) {
    final Vector? e = eye;
    final double z = math.min(height * activity, (e?.z ?? 0) / 2);
    if (e == null || z.abs() < 1e-3) return null;
    final double k = e.z / (e.z - z);
    final Offset about = centre + Offset(e.x, e.y);
    return Matrix4.translationValues(about.dx, about.dy, 0)
      ..multiply(Matrix4.diagonal3Values(k, k, 1))
      ..multiply(Matrix4.translationValues(-about.dx, -about.dy, 0));
  }
}

/// A point in space. Internal.
typedef Vector = ({double x, double y, double z});
