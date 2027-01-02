import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'spring_value.dart';

class _Recut extends ChangeNotifier {
  void now() => notifyListeners();
}

/// How a piece of glass moves: it leans towards the pointer, can be pulled like jelly, and floats.
///
/// Holds no widgets and no layers, so the motion can be tested without a screen.
class GlassBody extends ChangeNotifier {
  /// How far it can be pulled at most, in logical px.
  static const double reach = 520;

  final SpringValue _x = SpringValue(0, frequency: 2, dampingRatio: 0.62);
  final SpringValue _y = SpringValue(0, frequency: 2, dampingRatio: 0.62);
  final SpringValue _sx = SpringValue(1, frequency: 2.3, dampingRatio: 0.58);
  final SpringValue _sy = SpringValue(1, frequency: 2.3, dampingRatio: 0.58);
  final SpringValue _glow = SpringValue(0);
  final SpringValue _hover = SpringValue(0, frequency: 2.2);
  final SpringValue _hx = SpringValue(0, frequency: 3.2, dampingRatio: 0.85);
  final SpringValue _hy = SpringValue(0, frequency: 3.2, dampingRatio: 0.85);
  final SpringValue _mx = SpringValue(0, frequency: 2.2, dampingRatio: 0.82);
  final SpringValue _my = SpringValue(0, frequency: 2.2, dampingRatio: 0.82);
  final SpringValue _ms = SpringValue(1, dampingRatio: 0.85);
  final SpringValue _tx = SpringValue(0);
  final SpringValue _ty = SpringValue(0);
  final SpringValue _lift = SpringValue(0, frequency: 2, dampingRatio: 0.65);
  final SpringValue _push = SpringValue(0, frequency: 3.4, dampingRatio: 0.6);
  late final List<SpringValue> _all = <SpringValue>[
    _x, _y, _sx, _sy, _glow, _hover, _hx, _hy, _mx, _my, _ms, _tx, _ty, _lift, _push, //
  ];
  Offset _pointer = Offset.zero;
  Offset _device = Offset.zero;

  Offset _press = Offset.zero;
  bool _dragging = false;
  double _rise = 0;
  double _sway = 0;
  double _time = 0;

  /// How big it is at rest. Its render object keeps this up to date.
  Size size = Size.zero;

  /// For how long it has moved, in seconds.
  double get time => _time;

  /// How far it is from its place.
  Offset get shift => Offset(_x.value + _mx.value + _sway, _y.value + _my.value + _rise);

  /// How much wider it is than at rest.
  double get scaleX => _sx.value * _ms.value;

  /// How much taller it is than at rest.
  double get scaleY => _sy.value * _ms.value;

  /// Above 1 while it stretches. It bends light harder then.
  double get flex => 1 + (_sx.velocity.abs() * 0.25).clamp(0.0, 0.5);

  /// How present the pointer is above it, from 0 to 1.
  double get hover => _hover.value;

  /// How present the finger is on it, from 0 to 1.
  double get glow => _glow.value;

  /// Where the pointer is, from the top left corner at rest.
  Offset get hoverAt => Offset(_hx.value, _hy.value);

  /// Where it was pressed, from the top left corner at rest.
  Offset get pressedAt => _press;

  /// Where it turns to, each about -1 to 1: towards the right and towards the bottom.
  Offset get turn => Offset(_tx.value, _ty.value);

  /// How far it is lifted off and pushed down, from 0 to about 1.
  double get lift => _lift.value;

  /// See [lift].
  double get push => _push.value;

  /// The spring it turns with.
  void turnWith({required double frequency, required double dampingRatio}) {
    _tx
      ..frequency = frequency
      ..dampingRatio = dampingRatio;
    _ty
      ..frequency = frequency
      ..dampingRatio = dampingRatio;
  }

  /// It turns to the pointer or finger at [to], from (-1, -1) in the top left corner to (1, 1),
  /// lifted while it hovers and [pushed] down while it is pressed.
  void turnTo(Offset to, {bool pushed = false}) {
    _pointer = to;
    _lift.target = pushed ? 0 : 1;
    _push.target = pushed ? 1 : 0;
    _aim();
  }

  /// Nothing points at it any more: it swings back.
  void turnBack() {
    _pointer = Offset.zero;
    _lift.target = 0;
    _push.target = 0;
    _aim();
  }

  /// How the device is held, which turns it too.
  void lean(Offset by) {
    _device = by;
    _aim();
  }

  /// Lies flat at once.
  void lieFlat() {
    _pointer = _device = Offset.zero;
    for (final SpringValue s in <SpringValue>[_tx, _ty, _lift, _push]) {
      s.snapTo(0);
    }
  }

  /// Draws again without moving.
  void touch() => notifyListeners();

  /// What floats above the face and so may reach over the outline.
  final Set<Object> floating = <Object>{};

  /// Tells when the cut of the content may have changed: only while something floats.
  Listenable get recut => _recut;
  final _Recut _recut = _Recut();

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (floating.isNotEmpty) _recut.now();
  }

  @override
  void dispose() {
    _recut.dispose();
    super.dispose();
  }

  void _aim() {
    _tx.target = (_pointer.dx + _device.dx).clamp(-1.0, 1.0);
    _ty.target = (_pointer.dy + _device.dy).clamp(-1.0, 1.0);
  }

  /// Whether nothing moves.
  bool get isSettled => _rise == 0 && _sway == 0 && _all.every((SpringValue s) => s.isSettled);

  /// A finger or the mouse button went down at [at].
  void press(Offset at) {
    _dragging = true;
    leave();
    _press = at;
    _glow.target = 1;
  }

  /// It was pulled [way] px from where it was pressed. The further, the harder it holds on.
  void pull(Offset way) {
    _x.animateTo(way.dx * reach / (reach + way.dx.abs()), frequency: 5, dampingRatio: 0.75);
    _y.animateTo(way.dy * reach / (reach + way.dy.abs()), frequency: 5, dampingRatio: 0.75);
  }

  /// Let go: it swings back to its place.
  void release() {
    _dragging = false;
    _glow.target = 0;
    _x.animateTo(0, frequency: 1.7, dampingRatio: 0.42);
    _y.animateTo(0, frequency: 1.7, dampingRatio: 0.42);
  }

  /// A short squeeze, like a drop that was tapped.
  void nudge([double amount = 0.02]) {
    _sx.velocity -= amount * 14;
    _sy.velocity += amount * 9;
  }

  /// The pointer is over it at [at]. It moves up to [by] px towards it and grows by [grow].
  void hoverOver(Offset at, {required double by, required double grow}) {
    if (_dragging) return;
    if (_hover.value < 0.02) {
      _hx.snapTo(at.dx);
      _hy.snapTo(at.dy);
    } else {
      _hx.target = at.dx;
      _hy.target = at.dy;
    }
    _hover.target = 1;
    _mx.target = (at.dx / math.max(size.width / 2, 1) - 1).clamp(-1.0, 1.0) * by;
    _my.target = (at.dy / math.max(size.height / 2, 1) - 1).clamp(-1.0, 1.0) * by;
    _ms.target = 1 + grow;
  }

  /// The pointer has left it.
  void leave() {
    _hover.target = 0;
    _mx.target = 0;
    _my.target = 0;
    _ms.target = 1;
  }

  /// Moves on by [dt] seconds.
  ///
  /// [give] is how far it stretches when it is pulled, [float] how far it floats up and down in
  /// px, and [phase] keeps neighbours from floating in step. With [calm] only light changes.
  void step(double dt, {bool calm = false, double give = 1, double float = 0, double phase = 1}) {
    _time += dt;
    final double lift = calm || _dragging ? 0 : float;
    final double ease = 1 - math.exp(-dt * 3);
    _rise += (lift * math.sin(_time * 0.85 + phase * 0.9) - _rise) * ease;
    _sway += (lift * 0.4 * math.sin(_time * 0.53 + phase * 1.7) - _sway) * ease;
    if (lift == 0 && _rise.abs() < 0.01 && _sway.abs() < 0.01) _rise = _sway = 0;
    _stretch(give);
    for (final SpringValue s in _all) {
      s.step(dt);
    }
    if (calm) {
      for (final SpringValue s in <SpringValue>[_x, _y, _mx, _my]) {
        s.snapTo(0);
      }
      for (final SpringValue s in <SpringValue>[_sx, _sy, _ms]) {
        s.snapTo(1);
      }
      _rise = _sway = 0;
    }
    notifyListeners();
  }

  // It stays stretched for as long as it is away from its place, and speed stretches it further.
  // Pulled at an angle each side takes its share, and what gets longer gets thinner.
  void _stretch(double give) {
    double long(SpringValue s, double side) {
      final double away = s.value.abs() * 0.27 / math.max(side, 1);
      final double fast = math.min(s.velocity.abs() / 9000, 0.13);
      return math.min(math.sqrt(away * away + fast * fast) * give, 0.45);
    }

    final double mx = math.pow(_x.value.abs() + _x.velocity.abs() * 0.03, 2).toDouble();
    final double my = math.pow(_y.value.abs() + _y.velocity.abs() * 0.03, 2).toDouble();
    final double all = mx + my == 0 ? 1 : mx + my;
    final double ax = long(_x, size.width) * mx / all;
    final double ay = long(_y, size.height) * my / all;
    _sx.target = 1 + ax - ay * 0.6;
    _sy.target = 1 + ay - ax * 0.6;
  }
}
