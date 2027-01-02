import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How a piece of glass turns in space under the pointer or a finger, like a real object.
///
/// The side under the pointer goes back and the other side comes nearer, the glass lifts off what
/// lies below, and the light answers as if the lamp stood still. A press pushes it into the screen
/// at the pressed point. It swings on springs, and with reduced motion only the light moves.
///
/// ```dart
/// GlassSurface(tilt: GlassTilt.card, child: ...)
/// ```
@immutable
class GlassTilt {
  /// Creates a tilt. The default is [card].
  const GlassTilt({
    this.maxAngle = 12 * math.pi / 180,
    this.perspective = 0.0012,
    this.lift = 0.035,
    this.press = 0.035,
    this.glare = 0.5,
    this.frequency = 2.1,
    this.dampingRatio = 0.55,
    this.device,
  }) : assert(maxAngle >= 0 && maxAngle < math.pi / 3),
       assert(perspective >= 0),
       assert(frequency > 0),
       assert(dampingRatio > 0);

  /// Barely there, for bars and large panels.
  static const GlassTilt subtle = GlassTilt(
    maxAngle: 7 * math.pi / 180,
    lift: 0.015,
    press: 0.015,
    glare: 0.3,
    dampingRatio: 0.75,
  );

  /// For cards and panels.
  static const GlassTilt card = GlassTilt();

  /// For buttons: quicker, livelier, and it turns further.
  static const GlassTilt button = GlassTilt(
    maxAngle: 15 * math.pi / 180,
    lift: 0.07,
    press: 0.06,
    glare: 0.6,
    frequency: 2.8,
    dampingRatio: 0.48,
  );

  /// How far a side turns at most, in radians, for glass about 320 px long. Smaller glass turns
  /// further and wide bars less far.
  final double maxAngle;

  /// One over the distance of the eye in logical px, as in `Matrix4.setEntry(3, 2, value)`.
  final double perspective;

  /// How much bigger it gets while it is lifted towards the viewer, and how much smaller while it
  /// is pushed down.
  final double lift, press;

  /// How bright the reflection of the lamp on the face is, from 0 to 1.
  final double glare;

  /// The spring: swings per second, and below `1` it swings past its place.
  final double frequency, dampingRatio;

  /// Turns it as the device is held, if the app reads its sensors: `(1, 0)` turns it as a pointer
  /// on the right edge would, `(0, 1)` as one on the bottom edge. The package reads no sensors.
  final ValueListenable<Offset>? device;

  /// This tilt with the given values changed.
  GlassTilt copyWith({
    double? maxAngle,
    double? perspective,
    double? lift,
    double? press,
    double? glare,
    double? frequency,
    double? dampingRatio,
    ValueListenable<Offset>? device,
  }) => GlassTilt(
    maxAngle: maxAngle ?? this.maxAngle,
    perspective: perspective ?? this.perspective,
    lift: lift ?? this.lift,
    press: press ?? this.press,
    glare: glare ?? this.glare,
    frequency: frequency ?? this.frequency,
    dampingRatio: dampingRatio ?? this.dampingRatio,
    device: device ?? this.device,
  );

  @override
  bool operator ==(Object other) =>
      other is GlassTilt &&
      other.maxAngle == maxAngle &&
      other.perspective == perspective &&
      other.lift == lift &&
      other.press == press &&
      other.glare == glare &&
      other.frequency == frequency &&
      other.dampingRatio == dampingRatio &&
      other.device == device;

  @override
  int get hashCode =>
      Object.hash(maxAngle, perspective, lift, press, glare, frequency, dampingRatio, device);
}
