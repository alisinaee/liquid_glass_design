import 'package:flutter/foundation.dart';

/// Spacing grid constants aligned with Apple HIG layouts.
@immutable
class AppleSpacing {
  /// Creates an [AppleSpacing] scale.
  const AppleSpacing({
    this.xxs = 2.0,
    this.xs = 4.0,
    this.sm = 8.0,
    this.md = 12.0,
    this.lg = 16.0,
    this.xl = 24.0,
    this.xxl = 36.0,
    this.maxPad = 64.0,
  });

  /// Default Apple HIG spacing scale.
  static const AppleSpacing standard = AppleSpacing();

  /// Extra-extra-small spacing (`2px`).
  final double xxs;

  /// Extra-small spacing (`4px`).
  final double xs;

  /// Small spacing (`8px`).
  final double sm;

  /// Medium spacing (`12px`).
  final double md;

  /// Large spacing (`16px`).
  final double lg;

  /// Extra-large spacing (`24px`).
  final double xl;

  /// Double-extra-large spacing (`36px`).
  final double xxl;

  /// Upper bound for adaptive card padding (`64px`).
  final double maxPad;

  /// Computes a physical hairline width (`1 / devicePixelRatio`).
  static double hairline(double devicePixelRatio) =>
      1.0 / (devicePixelRatio > 0.0 ? devicePixelRatio : 1.0);

  /// Linearly interpolates between two [AppleSpacing] instances.
  static AppleSpacing lerp(AppleSpacing a, AppleSpacing b, double t) =>
      AppleSpacing(
        xxs: a.xxs + (b.xxs - a.xxs) * t,
        xs: a.xs + (b.xs - a.xs) * t,
        sm: a.sm + (b.sm - a.sm) * t,
        md: a.md + (b.md - a.md) * t,
        lg: a.lg + (b.lg - a.lg) * t,
        xl: a.xl + (b.xl - a.xl) * t,
        xxl: a.xxl + (b.xxl - a.xxl) * t,
        maxPad: a.maxPad + (b.maxPad - a.maxPad) * t,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppleSpacing &&
        other.xxs == xxs &&
        other.xs == xs &&
        other.sm == sm &&
        other.md == md &&
        other.lg == lg &&
        other.xl == xl &&
        other.xxl == xxl &&
        other.maxPad == maxPad;
  }

  @override
  int get hashCode => Object.hash(xxs, xs, sm, md, lg, xl, xxl, maxPad);
}

/// Continuous superellipse corner radii with responsive scaling helpers.
@immutable
class AppleRadii {
  /// Creates an [AppleRadii] scale.
  const AppleRadii({
    this.card = 38.0,
    this.row = 22.0,
    this.chip = 18.0,
    this.tap = 14.0,
    this.pill = 999.0,
  });

  /// Default Apple HIG superellipse radii scale.
  static const AppleRadii standard = AppleRadii();

  /// Primary floating glass card radius (`38px`).
  final double card;

  /// List row and sliding thumb radius (`22px`).
  final double row;

  /// Compact badge / install chip radius (`18px`).
  final double chip;

  /// Tap highlight / small control radius (`14px`).
  final double tap;

  /// Full capsule / dock pill radius (`999px`).
  final double pill;

  /// Scales [base] responsively for compact widths and short landscape screens.
  double scaled(
    double base, {
    required double viewportWidth,
    double viewportHeight = 800.0,
  }) {
    if (viewportHeight <= 560.0) {
      return base * 0.70;
    }
    if (viewportWidth <= 480.0) {
      return base * 0.82;
    }
    return base;
  }

  /// Linearly interpolates between two [AppleRadii] instances.
  static AppleRadii lerp(AppleRadii a, AppleRadii b, double t) => AppleRadii(
        card: a.card + (b.card - a.card) * t,
        row: a.row + (b.row - a.row) * t,
        chip: a.chip + (b.chip - a.chip) * t,
        tap: a.tap + (b.tap - a.tap) * t,
        pill: a.pill + (b.pill - a.pill) * t,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppleRadii &&
        other.card == card &&
        other.row == row &&
        other.chip == chip &&
        other.tap == tap &&
        other.pill == pill;
  }

  @override
  int get hashCode => Object.hash(card, row, chip, tap, pill);
}
