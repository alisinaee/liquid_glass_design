import 'dart:math' as math;

import 'package:flutter/physics.dart';

/// Analytical closed-form damped harmonic spring [Simulation].
///
/// Because position and velocity are evaluated analytically for any elapsed
/// time `t`, motion stays identical across 60, 90, 120, and 144 Hz displays
/// and never diverges after a dropped frame.
class GlassSpring extends Simulation {
  /// Creates a damped spring moving from [start] to [end].
  ///
  /// [frequency] is expressed in oscillations per second (Hz).
  /// [dampingRatio] of `1.0` is critically damped (no overshoot), `< 1.0` is
  /// underdamped (bouncy), and `> 1.0` is overdamped.
  GlassSpring({
    required this.start,
    required this.end,
    this.velocity = 0.0,
    this.frequency = 2.4,
    this.dampingRatio = 1.0,
    this.positionTolerance = 1e-4,
    this.velocityTolerance = 1e-3,
    super.tolerance,
  })  : assert(frequency > 0.0, 'frequency must be positive'),
        assert(dampingRatio > 0.0, 'dampingRatio must be positive');

  /// Initial position at `t = 0`.
  final double start;

  /// Target resting position.
  final double end;

  /// Initial velocity at `t = 0`.
  final double velocity;

  /// Natural frequency in cycles per second (Hz).
  final double frequency;

  /// Damping ratio (`1.0` = critically damped).
  final double dampingRatio;

  /// Absolute displacement threshold used by [isDone].
  final double positionTolerance;

  /// Absolute velocity threshold used by [isDone].
  final double velocityTolerance;

  double get _omega => frequency * math.pi * 2.0;

  @override
  double x(double time) {
    final double dt = math.max(0.0, time);
    final double x0 = start - end;
    final double v0 = velocity;
    final double w = _omega;
    final double z = dampingRatio;

    if (z < 1.0 - 1e-6) {
      final double wd = w * math.sqrt(1.0 - z * z);
      final double e = math.exp(-z * w * dt);
      final double c = math.cos(wd * dt);
      final double s = math.sin(wd * dt);
      return end + e * (x0 * c + ((v0 + z * w * x0) / wd) * s);
    } else if (z <= 1.0 + 1e-6) {
      final double e = math.exp(-w * dt);
      final double k = v0 + w * x0;
      return end + e * (x0 + k * dt);
    } else {
      final double s = math.sqrt(z * z - 1.0);
      final double r1 = -w * (z - s);
      final double r2 = -w * (z + s);
      final double c2 = (v0 - r1 * x0) / (r2 - r1);
      final double c1 = x0 - c2;
      return end + c1 * math.exp(r1 * dt) + c2 * math.exp(r2 * dt);
    }
  }

  @override
  double dx(double time) {
    final double dt = math.max(0.0, time);
    final double x0 = start - end;
    final double v0 = velocity;
    final double w = _omega;
    final double z = dampingRatio;

    if (z < 1.0 - 1e-6) {
      final double wd = w * math.sqrt(1.0 - z * z);
      final double e = math.exp(-z * w * dt);
      final double c = math.cos(wd * dt);
      final double s = math.sin(wd * dt);
      return e * (v0 * c - ((z * w * v0 + w * w * x0) / wd) * s);
    } else if (z <= 1.0 + 1e-6) {
      final double e = math.exp(-w * dt);
      final double k = v0 + w * x0;
      return e * (v0 - w * k * dt);
    } else {
      final double s = math.sqrt(z * z - 1.0);
      final double r1 = -w * (z - s);
      final double r2 = -w * (z + s);
      final double c2 = (v0 - r1 * x0) / (r2 - r1);
      final double c1 = x0 - c2;
      return c1 * r1 * math.exp(r1 * dt) + c2 * r2 * math.exp(r2 * dt);
    }
  }

  @override
  bool isDone(double time) {
    final double posErr = (x(time) - end).abs();
    final double velErr = dx(time).abs();
    return posErr < positionTolerance && velErr < velocityTolerance;
  }

  /// Creates a new [GlassSpring] configured with the same feel parameters for
  /// a transition from [start] to [end] with optional initial [velocity].
  GlassSpring copyWith({
    double? start,
    double? end,
    double? velocity,
    double? frequency,
    double? dampingRatio,
  }) =>
      GlassSpring(
        start: start ?? this.start,
        end: end ?? this.end,
        velocity: velocity ?? this.velocity,
        frequency: frequency ?? this.frequency,
        dampingRatio: dampingRatio ?? this.dampingRatio,
        positionTolerance: positionTolerance,
        velocityTolerance: velocityTolerance,
      );
}

/// Applies hyperbolic rubber-band resistance to an over-drag [offset].
///
/// The returned magnitude asymptotically approaches [limit] and preserves the
/// sign of [offset]. [factor] controls initial stiffness (default `0.55`).
double rubberBand(double offset, double limit, [double factor = 0.55]) {
  if (offset == 0.0 || limit <= 0.0) {
    return 0.0;
  }
  final double sign = offset < 0.0 ? -1.0 : 1.0;
  final double distance = offset.abs();
  final double scaled = distance * factor;
  return sign * (scaled * limit) / (limit + scaled);
}
