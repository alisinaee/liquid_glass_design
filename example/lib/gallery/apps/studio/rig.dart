/// What the parts of Studio set: the fill lamp, the iris, the colour of the key light, the
/// light sequence of the player and what the lamps do. The film moves them by itself; the
/// viewer takes them over.
library;

import 'dart:math' as math;
import 'dart:ui';

/// What the lamps do while the studio is the viewer's.
enum LampMode {
  orbit('Lamps orbit'),
  sweep('Lamps sweep'),
  still('Lamps stay still'),
  follow('Key lamp follows the pointer');

  const LampMode(this.label);

  final String label;
}

/// The range of the key light, in kelvin.
const double warmest = 3200, coolest = 7500;

/// The iris at rest: f 2.8.
const double restingIris = 0.4;

/// The f-number of an iris [v] from 0, wide open, to 1.
String fNumber(double v) {
  final double f = 1.4 * math.pow(2, v * 2.5);
  return 'f ${f < 9.95 ? f.toStringAsFixed(1) : f.round()}';
}

/// How bright the set is behind an iris [v]: 1 at rest, more when it is opened.
double exposureOf(double v) => 1 + (restingIris - v) * 0.95;

/// How far the background is out of focus behind an iris [v]: soft when open.
double focusOf(double v) => 1.5 + 20 * (1 - v) * (1 - v);

/// The colour of light of [kelvin].
Color kelvinColor(double kelvin) => kelvin < 5600
    ? Color.lerp(
        const Color(0xFFFFA65C),
        const Color(0xFFFFF3DE),
        ((kelvin - warmest) / (5600 - warmest)).clamp(0.0, 1.0),
      )!
    : Color.lerp(
        const Color(0xFFFFF3DE),
        const Color(0xFFBCD2FF),
        ((kelvin - 5600) / (coolest - 5600)).clamp(0.0, 1.0),
      )!;

/// How far the light sequence at [position], 0..1, has turned lamp [lamp] from its place.
double sequenceTurn(int lamp, double position) {
  final double a = math.sin(position * 2 * math.pi);
  return switch (lamp) {
    0 => 48 * a,
    1 => -30 * a,
    _ => -64 * a,
  };
}

/// How far the sequence slides the softbox.
double sequenceSlide(double position) => 90 * math.sin(position * 2 * math.pi);

/// How much of its strength the key lamp has at [position] of the sequence.
double sequenceDim(double position) =>
    0.7 + 0.3 * math.cos(position * 2 * math.pi);

/// One turn of the sequence takes this many seconds.
const double sequenceLength = 12;

/// The viewer's settings.
class Rig {
  bool fill = true;
  double iris = restingIris;
  double kelvin = 5600;
  bool playing = false;
  double sequence = 0;
  LampMode mode = LampMode.still;

  /// Seconds that the lamps have gone round or swept.
  double phase = 0;

  /// How far the mode has turned the lamps by now.
  double get turn => switch (mode) {
    LampMode.orbit => phase * 22,
    LampMode.sweep => 44 * math.sin(phase * 1.1),
    LampMode.still || LampMode.follow => 0,
  };

  bool get moving =>
      playing || mode == LampMode.orbit || mode == LampMode.sweep;

  void step(double dt) {
    phase += dt;
    if (playing) sequence = (sequence + dt / sequenceLength) % 1;
  }
}
