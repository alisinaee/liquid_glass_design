import 'dart:math' as math;
import 'dart:ui';

import '../motion/spring_value.dart';

/// Where the light comes from, shared by all glass below a `GlassLayerGroup`.
///
/// Glass reads it in every frame, so light can move without rebuilding a widget.
class GlassLight {
  /// Creates a light at [angleDegrees], clockwise from above.
  GlassLight({this.angleDegrees = 325, this.spin = 0}) {
    final Offset to = _target;
    _x.snapTo(to.dx);
    _y.snapTo(to.dy);
  }

  /// Where it comes from in degrees, clockwise. `0` is above and `90` is right.
  double angleDegrees;

  /// How many degrees it goes round per second.
  double spin;

  /// Turned further by this many radians, for example towards the pointer.
  double lean = 0;

  double _orbit = 0;
  final SpringValue _x = SpringValue(0, frequency: 1.2);
  final SpringValue _y = SpringValue(0, frequency: 1.2);

  Offset get _target {
    final double a = (angleDegrees - 90 + _orbit) * math.pi / 180 + lean;
    return Offset(math.cos(a), math.sin(a));
  }

  /// Towards the light. About 1 long, and a little less while it moves.
  Offset get direction => Offset(_x.value, _y.value);

  /// Moves on by [dt] seconds. With [calm] it stays where it is.
  void step(double dt, {bool calm = false}) {
    if (!calm) _orbit = (_orbit + spin * dt) % 360;
    final Offset to = _target;
    _x.target = to.dx;
    _y.target = to.dy;
    _x.step(dt);
    _y.step(dt);
  }
}
