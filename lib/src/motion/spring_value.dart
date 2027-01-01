import 'dart:math' as math;

/// A spring that is stepped frame by frame and can get a new [target] at any time.
///
/// Every step is solved exactly, so motion looks the same at 60, 90, 120 or 144 Hz and never
/// explodes after a dropped frame.
class SpringValue {
  /// Creates a spring that rests at [value].
  SpringValue(this.value, {this.frequency = 2.4, this.dampingRatio = 1.0}) : target = value;

  /// Where it is now.
  double value;

  /// Where it wants to be.
  double target;

  /// How fast it moves, in units per second.
  double velocity = 0;

  /// Swings per second.
  double frequency;

  /// `1` never overshoots, less swings.
  double dampingRatio;

  /// Whether it has come to rest.
  bool get isSettled => velocity == 0 && value == target;

  /// Jumps to [next] without moving.
  void snapTo(double next) {
    value = target = next;
    velocity = 0;
  }

  /// Sends it to [next], and changes how it swings if asked to.
  void animateTo(double next, {double? frequency, double? dampingRatio}) {
    target = next;
    this.frequency = frequency ?? this.frequency;
    this.dampingRatio = dampingRatio ?? this.dampingRatio;
  }

  /// Moves on by [dt] seconds.
  void step(double dt) {
    final double x0 = value - target;
    final double v0 = velocity;
    if (x0.abs() < 1e-4 && v0.abs() < 1e-3) {
      value = target;
      velocity = 0;
      return;
    }
    final double w = frequency * math.pi * 2;
    final double z = dampingRatio;
    if (z < 1) {
      final double wd = w * math.sqrt(1 - z * z);
      final double e = math.exp(-z * w * dt);
      final double c = math.cos(wd * dt);
      final double s = math.sin(wd * dt);
      value = target + e * (x0 * c + ((v0 + z * w * x0) / wd) * s);
      velocity = e * (v0 * c - ((z * w * v0 + w * w * x0) / wd) * s);
    } else {
      final double e = math.exp(-w * dt);
      final double k = v0 + w * x0;
      value = target + e * (x0 + k * dt);
      velocity = e * (v0 - w * k * dt);
    }
  }
}
