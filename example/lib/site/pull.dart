// `site/pull.ts`, and the part of `glass.ts` and `dock.ts` that moves what is
// pulled: every box and the bar can be pulled like jelly, and swing back.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// A damped spring with an exact step, as `gl/spring.ts`.
class Spring {
  Spring(this.value, [this.freq = 2.4, this.ratio = 1]) : target = value;
  double value, target, freq, ratio;
  double velocity = 0;

  bool get settled => velocity == 0 && value == target;

  void snap(double v) {
    value = target = v;
    velocity = 0;
  }

  void to(double v, [double? f, double? r]) {
    target = v;
    freq = f ?? freq;
    ratio = r ?? ratio;
  }

  void step(double dt) {
    final x0 = value - target, v0 = velocity;
    if (x0.abs() < 1e-4 && v0.abs() < 1e-3) {
      value = target;
      velocity = 0;
      return;
    }
    final w = freq * math.pi * 2, z = ratio;
    if (z < 1) {
      final wd = w * math.sqrt(1 - z * z);
      final e = math.exp(-z * w * dt);
      final c = math.cos(wd * dt), s = math.sin(wd * dt);
      value = target + e * (x0 * c + ((v0 + z * w * x0) / wd) * s);
      velocity = e * (v0 * c - ((z * w * v0 + w * w * x0) / wd) * s);
    } else {
      final e = math.exp(-w * dt);
      final k = v0 + w * x0;
      value = target + e * (x0 + k * dt);
      velocity = e * (v0 - w * k * dt);
    }
  }
}

/// How one kind of glass gives way.
class Give {
  const Give({
    required this.reach,
    required this.slop,
    required this.follow,
    required this.back,
    required this.size,
    this.squeeze = 0,
  });

  /// A box of text, as `GlassBody`.
  static const box = Give(
    reach: 520,
    slop: 6,
    follow: (5, .75),
    back: (1.7, .42),
    size: (2.3, .58),
  );

  /// The bar at the top, as `Bar`.
  static const bar = Give(
    reach: 110,
    slop: 18,
    follow: (6, .7),
    back: (2.2, .34),
    size: (3, .5),
    squeeze: .025,
  );

  /// How far it can be pulled at most, and from how far on a press is no click.
  final double reach, slop, squeeze;

  /// Frequency and damping while pulled, when let go, and of its size.
  final (double, double) follow, back, size;
}

/// `band`: it follows closely at first, and ever less the further it is pulled.
double band(double way, double reach) => way * reach / (reach + way.abs());

double _unband(double at, double reach) =>
    at * reach / math.max(reach - at.abs(), 1);

/// One piece of glass that can be pulled: its springs.
class Grip {
  Grip(this.give)
    : sx = Spring(1, give.size.$1, give.size.$2),
      sy = Spring(1, give.size.$1, give.size.$2);
  final Give give;

  final x = Spring(0, 2, .62), y = Spring(0, 2, .62);
  final Spring sx, sy;
  final glow = Spring(0, 2.4, 1), grow = Spring(0, 3, .5);
  bool held = false;

  /// Where it rests on the screen.
  Rect rest = Rect.zero;

  /// Where the pointer is on it.
  Offset pointer = Offset.zero;

  /// Another box was pressed into it in the last frame.
  bool pressed = false;

  /// How far a box is pressed into it from below.
  double push = 0;

  List<Spring> get _all => [x, y, sx, sy, glow, grow];

  bool get settled => _all.every((s) => s.settled) && push == 0;

  Offset get offset =>
      Offset(_unband(x.value, give.reach), _unband(y.value, give.reach));

  void press(Offset at) {
    held = true;
    pointer = at;
    glow.target = 1;
    grow.target = 1;
  }

  void pull(Offset way) {
    x.to(band(way.dx, give.reach), give.follow.$1, give.follow.$2);
    y.to(band(way.dy, give.reach), give.follow.$1, give.follow.$2);
  }

  void drop() {
    held = false;
    glow.target = 0;
    grow.target = 0;
    x.to(0, give.back.$1, give.back.$2);
    y.to(0, give.back.$1, give.back.$2);
  }

  /// A short squeeze, like a drop that was tapped.
  void nudge([double amount = .02]) {
    sx.velocity -= amount * 14;
    sy.velocity += amount * 9;
  }

  /// `flexTo`: stretched for as long as it is away, and by its speed. What
  /// gets longer gets thinner.
  void _flex(double w, double h, double flex) {
    double long(Spring s, double side) => math.min(
      math.sqrt(
            math.pow(s.value.abs() * .27 / math.max(side, 1), 2) +
                math.pow(math.min(s.velocity.abs() / 9000, .13), 2),
          ) *
          flex,
      .45,
    );
    final mx = math.pow(x.value.abs() + x.velocity.abs() * .03, 2);
    final my = math.pow(y.value.abs() + y.velocity.abs() * .03, 2);
    final all = mx + my == 0 ? 1 : mx + my;
    final ax = long(x, w) * mx / all, ay = long(y, h) * my / all;
    sx.target = 1 + ax - ay * .6;
    sy.target = 1 + ay - ax * .6;
  }

  void step(double dt, double flex, {bool bar = false}) {
    final squashed = bar && push > 0 && !held;
    if (squashed) {
      sx.target = 1.03;
      sy.target = .88;
    } else if (pressed) {
      sx.target = 1;
      sy.target = 1 + (1 - sx.value) * .4;
    } else {
      _flex(rest.width, bar ? rest.width * .5 : rest.height, flex);
    }
    pressed = false;
    for (final s in _all) {
      s.step(dt);
    }
    if (squashed && y.value > -push) {
      y.value = -push;
      y.velocity = 0;
    }
  }

  /// `pushAside`: pulled into its neighbour, the neighbour gives way. Both are
  /// soft, and they never overlap.
  void pushAside(Grip other) {
    final a = rest, b = other.rest;
    final side = b.left > a.left ? 1.0 : -1.0;
    final gap = (b.center.dx - a.center.dx).abs() - (a.width + b.width) / 2;
    final depth =
        x.value * side + a.width * (sx.value - 1) / 2 - gap + math.min(gap, 8);
    other.pressed = depth > 0;
    final way = math.max(other.x.value * side, depth > 0 ? depth * .75 : depth);
    if (way != other.x.value * side) {
      other.x.value = way * side;
      other.x.velocity = 0;
    }
    final widest = 1 + 2 * (way - depth) / b.width;
    final wide = depth > 0
        ? math.min(widest, 1 - depth * .5 / b.width)
        : widest;
    if (other.sx.value > wide) {
      other.sx.value = wide;
      other.sx.velocity = 0;
    }
  }

  /// How far its upper edge is pressed into what lies above it.
  double into(double bottom) =>
      -y.value +
      rest.height * (sy.value - 1) / 2 -
      math.max(0, rest.top - bottom - 8);
}

/// When the last pull ended. The click that ends a pull is not a click on
/// whatever was pulled.
class Pulled {
  static bool _click = true;

  /// False while, and just after, a pointer has pulled something further than
  /// a click would go.
  static bool get click => _click;
}

final Set<_PullState> _all = {};

/// Lets its child be pulled, also by its links and its text.
class Pull extends StatefulWidget {
  const Pull({
    super.key,
    required this.child,
    this.give = Give.box,
    this.flex = 3,
    this.radius = 38,
    this.nudge,
  });
  final Widget child;
  final Give give;

  /// How far it stretches, 1 is the usual setting.
  final double flex;
  final double radius;

  /// A new value gives it a short squeeze.
  final Object? nudge;

  @override
  State<Pull> createState() => _PullState();
}

class _PullState extends State<Pull> with SingleTickerProviderStateMixin {
  late final Grip grip = Grip(widget.give);
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  int? _id;
  Offset _from = Offset.zero, _zero = Offset.zero;
  bool _pulling = false, _touch = false;
  double _far = 0;

  bool get _bar => widget.give == Give.bar;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    _all.add(this);
  }

  @override
  void didUpdateWidget(Pull old) {
    super.didUpdateWidget(old);
    if (old.nudge != widget.nudge && old.nudge != null) {
      grip.nudge();
      _wake();
    }
  }

  @override
  void dispose() {
    _all.remove(this);
    _ticker.dispose();
    super.dispose();
  }

  void _wake() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration now) {
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 1 / 24);
    _last = now;
    grip.step(dt, widget.flex, bar: _bar);
    if (_pulling && !_bar) {
      for (final o in _all) {
        if (o == this || o._bar) continue;
        grip.pushAside(o.grip);
        o._wake();
      }
    }
    if (!_bar) {
      // What is pulled up pushes the buttons above aside.
      for (final o in _all.where((o) => o._bar)) {
        final push = math.max(0.0, grip.into(o.grip.rest.bottom));
        if (push > 0 || o.grip.push > 0) {
          o.grip.push = push;
          o._wake();
        }
      }
    }
    setState(() {});
    if (grip.settled && !grip.held) _ticker.stop();
  }

  void _measure() {
    final box = context.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      grip.rest = box.localToGlobal(Offset.zero) & box.size;
    }
  }

  void _down(PointerDownEvent e) {
    if (_id != null || e.buttons != kPrimaryButton) return;
    // The scrollbar is not a part of the glass.
    if (e.kind == PointerDeviceKind.mouse && _onScrollbar(e.position)) return;
    _measure();
    for (final o in _all) {
      if (o != this) o._measure();
    }
    _id = e.pointer;
    _from = _zero = e.position;
    _far = 0;
    _pulling = false;
    _touch = e.kind != PointerDeviceKind.mouse;
    Pulled._click = true;
    grip.press(e.position - grip.rest.topLeft);
    _wake();
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _id) return;
    final way = e.position - _from;
    _far = math.max(_far, way.distance);
    final slop = widget.give.slop;
    final start = _touch ? math.min(slop, 10) : 5;
    if (!_pulling) {
      if (_far < start) return;
      // On a touch screen up and down belongs to the text.
      if (_touch && way.dy.abs() > way.dx.abs() && _scrolls(way.dy)) {
        return _end();
      }
      // It is caught where it is, also while it still swings.
      _zero = e.position - grip.offset;
      _pulling = true;
    }
    if (_far > (_touch ? start : slop)) Pulled._click = false;
    grip.press(e.position - grip.rest.topLeft);
    grip.pull(e.position - _zero);
    _wake();
  }

  /// Whether a point lies in the 14 px at the right edge of a text that
  /// scrolls.
  bool _onScrollbar(Offset at) {
    var on = false;
    void visit(Element e) {
      if (e is StatefulElement && e.state is ScrollableState) {
        final p = (e.state as ScrollableState).position;
        final box = e.findRenderObject();
        if (p.axis == Axis.vertical &&
            p.maxScrollExtent > 0.5 &&
            box is RenderBox &&
            box.hasSize) {
          final rect = box.localToGlobal(Offset.zero) & box.size;
          if (rect.contains(at) && at.dx > rect.right - 14) on = true;
        }
      }
      if (!on) e.visitChildren(visit);
    }

    context.visitChildElements(visit);
    return on;
  }

  /// Whether the text under the finger can still go that way.
  bool _scrolls(double dy) {
    var can = false;
    void visit(Element e) {
      if (e is StatefulElement && e.state is ScrollableState) {
        final p = (e.state as ScrollableState).position;
        if (p.axis == Axis.vertical &&
            (dy > 0 ? p.extentBefore > 0.5 : p.extentAfter > 0.5)) {
          can = true;
        }
      }
      if (!can) e.visitChildren(visit);
    }

    context.visitChildElements(visit);
    return can;
  }

  void _end() {
    _id = null;
    _pulling = false;
    // After the click of this release, if there is one.
    scheduleMicrotask(() => Pulled._click = true);
    grip.drop();
    _wake();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return widget.child;
    }
    final s = 1 + grip.grow.value * widget.give.squeeze;
    final held = _pulling;
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: (e) => e.pointer == _id ? _end() : null,
      onPointerCancel: (e) => e.pointer == _id ? _end() : null,
      child: MouseRegion(
        cursor: held ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
        // A link in the box has its own pointer: a held box is grabbed all over.
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Transform.translate(
              offset: Offset(grip.x.value, grip.y.value),
              child: Transform.scale(
                scaleX: s * grip.sx.value,
                scaleY: s * grip.sy.value,
                child: CustomPaint(
                  // Under a mouse the glass already glows from hovering, which
                  // is stronger: the site takes the larger of the two.
                  foregroundPainter: _bar || !_touch || grip.glow.value < .005
                      ? null
                      : _Glow(
                          grip.pointer,
                          grip.glow.value * .2,
                          widget.radius,
                        ),
                  child: widget.child,
                ),
              ),
            ),
            if (held)
              const Positioned.fill(
                child: MouseRegion(
                  cursor: SystemMouseCursors.grabbing,
                  opaque: false,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The light where the pointer holds it.
class _Glow extends CustomPainter {
  _Glow(this.at, this.alpha, this.radius);
  final Offset at;
  final double alpha, radius;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.max(size.width, size.height) * .55;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.fromRGBO(255, 255, 255, alpha),
            const Color(0x00FFFFFF),
          ],
        ).createShader(Rect.fromCircle(center: at, radius: r)),
    );
  }

  @override
  bool shouldRepaint(_Glow old) => old.at != at || old.alpha != alpha;
}
