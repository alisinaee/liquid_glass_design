/// The motion of the liquid: twelve pieces of glass that are loose drops or shapes of a screen.
///
/// Pure Dart, with a fixed time step, so that it moves the same at every frame rate and from the
/// same seed.
library;

import 'dart:math' as math;

/// How many pieces there are: as many as one `GlassMerge` draws.
const int pieceCount = 12;

/// The step of the simulation in seconds.
const double fixedStep = 1 / 120;

/// A drop never moves faster than this. A `GlassMerge` takes a bigger change in one frame for a
/// jump and follows it with a spring of its own.
const double maxSpeed = 1400;

/// How big a piece is at most while it flows to its place in a screen, before it swells.
const double dropletSize = 78;

/// Where a piece wants to be.
class Goal {
  const Goal({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.radius = 999,
    this.exponent = 2,
    this.tint = 0,
    this.loose = false,
    this.bob = 0,
    this.delay = 0,
    this.content = 0,
  });

  /// A loose drop that lives around ([x], [y]).
  const Goal.drop(this.x, this.y, double size, {this.tint = 0})
    : width = size,
      height = size,
      radius = 999,
      exponent = 2,
      loose = true,
      bob = 0,
      delay = 0,
      content = 0;

  /// The middle and the size.
  final double x, y, width, height;

  /// Corners.
  final double radius, exponent;

  /// ARGB of the colour in the glass, 0 for none.
  final int tint;

  /// Loose drops float, the others are drawn to their place by a spring.
  final bool loose;

  /// How far it floats around its place in a screen.
  final double bob;

  /// Seconds before it starts to take its size, so that a screen builds up in order.
  final double delay;

  /// What is on it, 0 for nothing.
  final int content;
}

class _Spring {
  _Spring(this.value);

  double value;
  double velocity = 0;

  void step(double to, double dt, double frequency, double damping) {
    final double w = 2 * math.pi * frequency;
    velocity += (w * w * (to - value) - 2 * damping * w * velocity) * dt;
    value += velocity * dt;
  }

  void snap(double to) {
    value = to;
    velocity = 0;
  }
}

/// One piece of glass.
class Body {
  Body(this.index, Goal to, this._phase)
    : goal = to,
      _x = _Spring(to.x),
      _y = _Spring(to.y),
      _w = _Spring(to.width),
      _h = _Spring(to.height),
      _sw = to.width,
      _sh = to.height,
      content = to.content;

  final int index;
  Goal goal;
  final double _phase;
  final _Spring _x, _y, _w, _h;

  // How much longer than high a moving or struck drop is.
  final _Spring _squash = _Spring(0);

  // The size it heads for, which waits for the delay of a goal.
  double _sw, _sh;
  double _wait = 0;

  /// What is on it, and how far that has appeared (0..1).
  int content;
  final _Spring _reveal = _Spring(1);

  // Held by a finger, pulled from its place, or sent on an errand.
  (double, double)? _held;
  (double, double) _pull = (0, 0);
  bool _torn = false;
  (double, double)? _errand;
  double _errandLeft = 0;

  /// The middle.
  double get x => _x.value;
  double get y => _y.value;
  double get vx => _x.velocity;
  double get vy => _y.velocity;

  double get _m {
    final double m = _squash.value.clamp(-0.4, 0.4);
    return math.sqrt(1 + m.abs() * 0.9);
  }

  /// The box as it is drawn. A loose drop keeps its area while it stretches.
  double get width =>
      math.max(1, _squash.value >= 0 ? _w.value * _m : _w.value / _m);
  double get height =>
      math.max(1, _squash.value >= 0 ? _h.value / _m : _h.value * _m);

  double get reveal => _reveal.value.clamp(0.0, 1.0);

  /// How far it is from the droplet it travels as to the shape it becomes (0..1).
  double get shaped {
    if (loose) return 0;
    final double from = math.min(
      dropletSize,
      math.min(goal.width, goal.height) * 0.7,
    );
    final double to = math.min(goal.width, goal.height);
    return ((math.min(_w.value, _h.value) - from) / math.max(1, to - from))
        .clamp(0.0, 1.0);
  }

  /// Its corners right now: round while it is small.
  double get radius {
    if (loose) return 999;
    final double round = math.min(width, height) / 2;
    final double k = shaped * shaped * shaped;
    return round + (math.min(goal.radius, round) - round) * k;
  }

  /// Half its size, as if it were round.
  double get r => math.min(_w.value, _h.value) / 2;

  bool get isHeld => _held != null;
  bool get loose => goal.loose || _torn;

  /// Whether the point ([px], [py]) is on it.
  bool contains(double px, double py, [double slack = 0]) =>
      (px - x).abs() <= width / 2 + slack &&
      (py - y).abs() <= height / 2 + slack;
}

/// The liquid.
class Simulation {
  Simulation({
    required this.width,
    required this.height,
    required List<Goal> goals,
    int seed = 7,
  }) : assert(goals.length == pieceCount) {
    final math.Random random = math.Random(seed);
    bodies = <Body>[
      for (int i = 0; i < pieceCount; i++)
        Body(i, goals[i], random.nextDouble() * math.pi * 2),
    ];
    for (final Body b in bodies) {
      if (b.goal.loose) {
        b._x.velocity = (random.nextDouble() - 0.5) * 60;
        b._y.velocity = (random.nextDouble() - 0.5) * 60;
      }
    }
  }

  /// The room that drops stay in.
  double width, height;

  /// Kept free at the top.
  double ceiling = 0;

  late final List<Body> bodies;

  /// Seconds that have been simulated.
  double time = 0;
  double _spare = 0;

  /// Gravity in px/s², from the tilt of the device or the pointer.
  double gravityX = 0, gravityY = 0;

  /// Wander and breathing. Without them the liquid comes to rest.
  bool ambient = true;

  /// 0..1, how strongly loose and floating drops pulse.
  double beat = 0;

  // A finger that rests or moves over the drops.
  (double, double, double, double)? _finger;

  bool _asleep = false;

  /// Whether nothing moves, and nothing will by itself.
  bool get isAsleep => _asleep;

  void wake() => _asleep = false;

  /// Takes new places. With [calm] everything is there at once.
  void aim(List<Goal> goals, {bool calm = false}) {
    assert(goals.length == pieceCount);
    wake();
    for (int i = 0; i < pieceCount; i++) {
      final Body b = bodies[i];
      final Goal g = goals[i];
      b
        ..goal = g
        .._torn = false
        .._held = null
        .._errand = null
        .._pull = (0, 0);
      if (calm) {
        b._x.snap(g.x);
        b._y.snap(g.y);
        b._w.snap(g.width);
        b._h.snap(g.height);
        b._squash.snap(0);
        b
          .._sw = g.width
          .._sh = g.height
          .._wait = 0
          ..content = g.content
          .._reveal.snap(1);
      } else {
        b._wait = g.delay;
      }
    }
  }

  /// Moves on by [dt] seconds, in steps of [fixedStep]. A long pause counts as a short one.
  void advance(double dt) {
    if (_asleep || !dt.isFinite || dt <= 0) return;
    _spare += math.min(dt, 0.1);
    while (_spare >= fixedStep - 1e-9) {
      _spare -= fixedStep;
      _step(fixedStep);
    }
  }

  void _step(double dt) {
    time += dt;
    final List<(double, double)> push = List<(double, double)>.filled(
      pieceCount,
      (0, 0),
    );
    _cohere(push);
    bool still = true;
    for (final Body b in bodies) {
      b.loose ? _float(b, push[b.index], dt) : _settle(b, dt);
      _reveals(b, dt);
      if (b._held != null ||
          b._errand != null ||
          b._wait > 0 ||
          b.vx.abs() > 2 ||
          b.vy.abs() > 2 ||
          b._w.velocity.abs() > 2 ||
          b._h.velocity.abs() > 2 ||
          b._squash.velocity.abs() > 0.05 ||
          b._reveal.velocity.abs() > 0.02 ||
          b.content != b.goal.content) {
        still = false;
      }
    }
    _finger = null;
    if (still && !ambient) _asleep = true;
  }

  void _reveals(Body b, double dt) {
    final Goal g = b.goal;
    if (b.content != g.content) {
      // What was on it goes first, fast.
      b._reveal.step(0, dt, 7, 1);
      if (b._reveal.value < 0.04) {
        b
          ..content = g.content
          .._reveal.snap(0);
      }
      return;
    }
    // New content waits until the shape is nearly there.
    final bool there =
        (b._w.value - g.width).abs() < g.width * 0.16 + 4 &&
        (b._h.value - g.height).abs() < g.height * 0.16 + 4 &&
        (b.x - g.x).abs() < 34 &&
        (b.y - g.y).abs() < 34;
    if (there || b._reveal.value > 0.5) {
      b._reveal.step(1, dt, 2.6, 0.72);
    } else {
      b._reveal.step(0, dt, 7, 1);
    }
  }

  // Drops reach for each other, touch, neck and let go again.
  void _cohere(List<(double, double)> push) {
    for (int i = 0; i < pieceCount; i++) {
      final Body a = bodies[i];
      if (!a.loose) continue;
      for (int j = i + 1; j < pieceCount; j++) {
        final Body b = bodies[j];
        if (!b.loose) continue;
        double dx = b.x - a.x, dy = b.y - a.y;
        double d = math.sqrt(dx * dx + dy * dy);
        if (d < 0.01) {
          dx = 1;
          dy = 0;
          d = 1;
        }
        final double gap = d - a.r - b.r;
        final double soft = math.min(a.r, b.r) * 0.55;
        double f = 0;
        if (gap < -soft) {
          f = (gap + soft) * 16; // Pushed apart.
        } else if (gap > 0 && gap < 56) {
          f = 46 * (1 - gap / 56); // Drawn together.
        }
        if (f == 0) continue;
        final double fx = dx / d * f, fy = dy / d * f;
        push[i] = (push[i].$1 + fx, push[i].$2 + fy);
        push[j] = (push[j].$1 - fx, push[j].$2 - fy);
      }
    }
  }

  void _float(Body b, (double, double) push, double dt) {
    final Goal g = b.goal;
    final double t = time + b._phase * 5;
    if (b._held case (final double hx, final double hy)) {
      // Close behind the finger, without overshooting.
      b._x.step(hx, dt, 7, 0.9);
      b._y.step(hy, dt, 7, 0.9);
    } else if (b._errand case (final double ex, final double ey)) {
      b._x.step(ex, dt, 1.5, 0.85);
      b._y.step(ey, dt, 1.5, 0.85);
      b._errandLeft -= dt;
      if (b._errandLeft <= 0) {
        b
          .._errand = null
          .._torn = false;
      }
    } else {
      double ax = push.$1 + gravityX, ay = push.$2 + gravityY;
      if (ambient) {
        // Around its own place, which drifts, so that neighbours meet and part again.
        final double hx =
            g.x + math.sin(t * 0.37) * 46 + math.sin(t * 0.91) * 12;
        final double hy =
            g.y + math.cos(t * 0.29) * 40 + math.sin(t * 0.73) * 12;
        final double hold = gravityX.abs() + gravityY.abs() > 120 ? 0.15 : 1.6;
        ax += (hx - b.x) * hold;
        ay += (hy - b.y) * hold;
      }
      if (_finger case (
        final double px,
        final double py,
        final double pvx,
        final double pvy,
      )) {
        final double dx = b.x - px, dy = b.y - py;
        final double d = math.sqrt(dx * dx + dy * dy);
        final double reach = b.r + 90;
        if (d < reach && d > 0.01) {
          final double near = 1 - d / reach;
          final double speed = math.sqrt(pvx * pvx + pvy * pvy);
          if (speed > 60) {
            // A finger drawn through water takes it along and pushes it aside.
            ax += pvx * near * 5 + dx / d * speed * near * 2.4;
            ay += pvy * near * 5 + dy / d * speed * near * 2.4;
          } else if (d > b.r * 0.5) {
            ax -= dx / d * 160 * near;
            ay -= dy / d * 160 * near;
          }
        }
      }
      final double drag = math.exp(-1.15 * dt);
      b._x.velocity = (b._x.velocity + ax * dt) * drag;
      b._y.velocity = (b._y.velocity + ay * dt) * drag;
      b._x.value += b._x.velocity * dt;
      b._y.value += b._y.velocity * dt;
    }

    final double speed = math.sqrt(b.vx * b.vx + b.vy * b.vy);
    if (speed > maxSpeed) {
      b._x.velocity *= maxSpeed / speed;
      b._y.velocity *= maxSpeed / speed;
    }
    _walls(b);

    final double breath = ambient
        ? 1 + math.sin(t * 1.7) * 0.022 + _pulse(b)
        : 1;
    if (b._wait > 0) {
      b._wait -= dt;
    } else {
      b
        .._sw = g.width
        .._sh = g.height;
    }
    b._w.step(b._sw * breath, dt, 2, 0.62);
    b._h.step(b._sh * breath, dt, 2, 0.62);
    // Longer along the way it goes, and it wobbles after a knock.
    final double s2 = b.vx * b.vx + b.vy * b.vy;
    final double along = s2 < 1 ? 0 : (b.vx * b.vx - b.vy * b.vy) / s2;
    b._squash.step(along * math.min(0.34, math.sqrt(s2) / 2200), dt, 3.2, 0.34);
  }

  double _pulse(Body b) {
    if (beat <= 0) return 0;
    final double at = (time * 2 + b.index * 0.13) % 1;
    return beat * 0.2 * math.exp(-at * 6);
  }

  void _walls(Body b) {
    final double hx = math.min(b.width, width) / 2,
        hy = math.min(b.height, height) / 2;
    if (b.x < hx) {
      b._x.value = hx;
      if (b.vx < 0) b._x.velocity = -b.vx * 0.55;
    } else if (b.x > width - hx) {
      b._x.value = width - hx;
      if (b.vx > 0) b._x.velocity = -b.vx * 0.55;
    }
    if (b.y < ceiling + hy) {
      b._y.value = ceiling + hy;
      if (b.vy < 0) b._y.velocity = -b.vy * 0.55;
    } else if (b.y > height - hy) {
      b._y.value = height - hy;
      if (b.vy > 0) b._y.velocity = -b.vy * 0.55;
    }
  }

  // A piece of a screen: on springs to its place.
  void _settle(Body b, double dt) {
    final Goal g = b.goal;
    final double t = time + b._phase * 5;
    final double bx = ambient ? math.sin(t * 0.8) * g.bob : 0;
    final double by = ambient ? math.cos(t * 0.6) * g.bob : 0;
    double tx = g.x + bx, ty = g.y + by;
    if (b._wait > 0) {
      b._wait -= dt;
      final double drop = math.min(dropletSize, math.min(g.width, g.height));
      b
        .._sw = drop
        .._sh = drop;
    } else {
      b
        .._sw = g.width
        .._sh = g.height;
    }
    double tw = b._sw, th = b._sh;
    // Pulled like jelly: longer towards the finger, thinner across.
    final (double px, double py) = b._pull;
    if (px != 0 || py != 0) {
      final double ox = _rubber(px), oy = _rubber(py);
      tx += ox * 0.55;
      ty += oy * 0.55;
      tw += ox.abs() - oy.abs() * 0.35;
      th += oy.abs() - ox.abs() * 0.35;
    }
    if (g.bob > 0 && beat > 0) {
      final double p = 1 + _pulse(b);
      tw *= p;
      th *= p;
    }
    b._x.step(tx, dt, 2.1, 0.74);
    b._y.step(ty, dt, 2.1, 0.74);
    b._w.step(tw, dt, 1.9, 0.66);
    b._h.step(th, dt, 1.9, 0.66);
    b._squash.step(0, dt, 3.2, 0.34);
  }

  static double _rubber(double d) =>
      d.sign * 90 * (1 - 1 / (d.abs() / 150 + 1));

  // Input.

  /// A finger or mouse at ([x], [y]) that moves with ([vx], [vy]), for the next step.
  void stir(double x, double y, double vx, double vy) {
    wake();
    _finger = (x, y, vx, vy);
  }

  /// The piece on top at ([x], [y]), loose drops first.
  int? pieceAt(double x, double y, {double slack = 8}) {
    for (final bool loose in <bool>[true, false]) {
      for (final Body b in bodies.reversed) {
        if (b.loose == loose && b.contains(x, y, slack)) return b.index;
      }
    }
    return null;
  }

  /// Takes hold of a loose drop.
  void hold(int i, double x, double y) {
    wake();
    bodies[i]._held = (x, y);
  }

  /// Lets a drop go with the speed of the finger.
  void fling(int i, double vx, double vy) {
    wake();
    final Body b = bodies[i];
    if (b._held == null) return;
    b._held = null;
    b._x.velocity = vx.clamp(-maxSpeed, maxSpeed);
    b._y.velocity = vy.clamp(-maxSpeed, maxSpeed);
  }

  /// A ring of force from ([x], [y]).
  void ripple(double x, double y, {double strength = 520}) {
    wake();
    for (final Body b in bodies) {
      final double dx = b.x - x, dy = b.y - y;
      final double d = math.max(1, math.sqrt(dx * dx + dy * dy));
      final double near = math.max(0, 1 - d / 420);
      if (near == 0) continue;
      final double f = strength * near * (b.loose ? 1 : 0.35);
      b._x.velocity += dx / d * f;
      b._y.velocity += dy / d * f;
      b._squash.velocity += (dx.abs() > dy.abs() ? -1 : 1) * near * 3;
    }
  }

  /// Presses into a piece: it gives way and swings back.
  void dent(int i) {
    wake();
    final Body b = bodies[i];
    b._w.velocity -= math.min(140, b._w.value * 0.7);
    b._h.velocity -= math.min(110, b._h.value * 0.55);
  }

  /// Pulls the shape [i] by ([dx], [dy]) from where the finger took it.
  void pull(int i, double dx, double dy) {
    wake();
    bodies[i]._pull = (dx, dy);
  }

  void release(int i) {
    wake();
    bodies[i]._pull = (0, 0);
  }

  /// Takes the drop [i] out of the shape it is in, to ([x], [y]) in the hand.
  void tear(int i, double x, double y, {double size = 62}) {
    wake();
    final Body b = bodies[i];
    b
      .._torn = true
      .._sw = size
      .._sh = size
      .._held = (x, y);
    b._x.snap(x);
    b._y.snap(y);
    b._w.snap(size * 0.7);
    b._h.snap(size * 0.7);
  }

  /// Moves a torn or held drop.
  void drag(int i, double x, double y) {
    wake();
    if (bodies[i]._held != null) bodies[i]._held = (x, y);
  }

  /// A torn drop flows home.
  void sendHome(int i) {
    wake();
    final Body b = bodies[i];
    b
      .._torn = false
      .._held = null
      .._wait = 0.28;
  }

  /// Sends the piece [i] from one place to another, and back to where it belongs.
  void errand(
    int i,
    (double, double) from,
    (double, double) to, {
    double size = 38,
  }) {
    wake();
    final Body b = bodies[i];
    b
      .._torn = true
      .._sw = size
      .._sh = size
      .._held = null
      .._errand = to
      .._errandLeft = 0.75;
    b._x.snap(from.$1);
    b._y.snap(from.$2);
    b._w.snap(size);
    b._h.snap(size);
  }
}
