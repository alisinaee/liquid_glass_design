import 'dart:math' as math;

/// Damped spring with an exact solution per step, so motion looks the same at
/// 60, 90, 120 or 144 Hz and never explodes after a dropped frame.
class Spring {
  /// [freq] is oscillations per second, [ratio] 1 means no overshoot.
  Spring([this.value = 0, this.freq = 2.4, this.ratio = 1]) : target = value;

  double value;
  double target;
  double velocity = 0;
  double freq;
  double ratio;

  /// Jump without animating.
  void snap(double v) {
    value = v;
    target = v;
    velocity = 0;
  }

  void to(double next, [double? freq, double? ratio]) {
    target = next;
    this.freq = freq ?? this.freq;
    this.ratio = ratio ?? this.ratio;
  }

  bool get settled => velocity == 0 && value == target;

  double step(double dt) {
    final x0 = value - target;
    final v0 = velocity;
    if (x0.abs() < 1e-4 && v0.abs() < 1e-3) {
      value = target;
      velocity = 0;
      return value;
    }
    final w = freq * math.pi * 2;
    final z = ratio;
    if (z < 1) {
      final wd = w * math.sqrt(1 - z * z);
      final e = math.exp(-z * w * dt);
      final c = math.cos(wd * dt);
      final s = math.sin(wd * dt);
      value = target + e * (x0 * c + ((v0 + z * w * x0) / wd) * s);
      velocity = e * (v0 * c - ((z * w * v0 + w * w * x0) / wd) * s);
    } else {
      final e = math.exp(-w * dt);
      final k = v0 + w * x0;
      value = target + e * (x0 + k * dt);
      velocity = e * (v0 - w * k * dt);
    }
    return value;
  }
}

double clampD(double v, double lo, double hi) =>
    v < lo ? lo : (v > hi ? hi : v);
double lerpD(double a, double b, double t) => a + (b - a) * t;
