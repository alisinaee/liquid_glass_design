import 'package:flutter/foundation.dart';

import '../motion/glass_spring.dart';

/// Describes the frequency and damping ratio of a spring animation preset.
@immutable
class AppleSpringPreset {
  /// Creates an [AppleSpringPreset].
  const AppleSpringPreset({
    required this.frequency,
    required this.dampingRatio,
  });

  /// Natural oscillation frequency in Hz.
  final double frequency;

  /// Damping ratio (`1.0` = critically damped, `< 1.0` = slight bounce).
  final double dampingRatio;

  /// Instantiates a [GlassSpring] simulation using this preset.
  GlassSpring create({
    required double start,
    required double end,
    double velocity = 0.0,
  }) =>
      GlassSpring(
        start: start,
        end: end,
        velocity: velocity,
        frequency: frequency,
        dampingRatio: dampingRatio,
      );

  /// Linearly interpolates between two [AppleSpringPreset] values.
  static AppleSpringPreset lerp(
    AppleSpringPreset a,
    AppleSpringPreset b,
    double t,
  ) =>
      AppleSpringPreset(
        frequency: a.frequency + (b.frequency - a.frequency) * t,
        dampingRatio: a.dampingRatio + (b.dampingRatio - a.dampingRatio) * t,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppleSpringPreset &&
        other.frequency == frequency &&
        other.dampingRatio == dampingRatio;
  }

  @override
  int get hashCode => Object.hash(frequency, dampingRatio);
}

/// Collection of analytical spring presets calibrated for Apple HIG motion.
@immutable
class AppleMotion {
  /// Creates an [AppleMotion] token bundle.
  const AppleMotion({
    this.snap = const AppleSpringPreset(frequency: 3.6, dampingRatio: 0.92),
    this.morph = const AppleSpringPreset(frequency: 2.2, dampingRatio: 0.98),
    this.detent = const AppleSpringPreset(frequency: 2.6, dampingRatio: 0.86),
    this.dock = const AppleSpringPreset(frequency: 3.1, dampingRatio: 0.88),
    this.hover = const AppleSpringPreset(frequency: 4.2, dampingRatio: 1.0),
    this.menuGrow = const AppleSpringPreset(frequency: 2.8, dampingRatio: 0.90),
  });

  /// Default Apple HIG spring preset suite.
  static const AppleMotion standard = AppleMotion();

  /// Crisp interactive snap (buttons, switches, segmented controls).
  final AppleSpringPreset snap;

  /// Smooth surface morph (cards, layout transitions).
  final AppleSpringPreset morph;

  /// Sheet and popover detent settle with subtle physical bounce.
  final AppleSpringPreset detent;

  /// Floating dock indicator slide and collision push-aside.
  final AppleSpringPreset dock;

  /// Fast critically damped pointer hover shift and sheen.
  final AppleSpringPreset hover;

  /// Diagonal menu expansion and zoom transition.
  final AppleSpringPreset menuGrow;

  /// Linearly interpolates between two [AppleMotion] bundles.
  static AppleMotion lerp(AppleMotion a, AppleMotion b, double t) =>
      AppleMotion(
        snap: AppleSpringPreset.lerp(a.snap, b.snap, t),
        morph: AppleSpringPreset.lerp(a.morph, b.morph, t),
        detent: AppleSpringPreset.lerp(a.detent, b.detent, t),
        dock: AppleSpringPreset.lerp(a.dock, b.dock, t),
        hover: AppleSpringPreset.lerp(a.hover, b.hover, t),
        menuGrow: AppleSpringPreset.lerp(a.menuGrow, b.menuGrow, t),
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppleMotion &&
        other.snap == snap &&
        other.morph == morph &&
        other.detent == detent &&
        other.dock == dock &&
        other.hover == hover &&
        other.menuGrow == menuGrow;
  }

  @override
  int get hashCode => Object.hash(snap, morph, detent, dock, hover, menuGrow);
}
