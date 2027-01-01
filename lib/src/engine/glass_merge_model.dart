import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../motion/spring_value.dart';

/// How a piece of glass comes and goes inside a `GlassMerge`, and how it changes its place.
enum GlassTransition {
  /// It grows out of the glass beside it and melts back into it. Without glass within the
  /// spacing of the `GlassMerge` it materializes.
  matchedGeometry,

  /// It appears and disappears where it is, by its lens.
  materialize,

  /// It is there or it is not, without movement.
  identity,
}

/// Where a piece of glass in a `GlassMerge` wants to be and what it is like. Internal.
@immutable
class GlassMergeShape {
  /// Creates a shape.
  const GlassMergeShape({
    required this.rect,
    required this.radius,
    this.cornerExponent = 5,
    this.presence = 1,
    this.tint,
    this.transition = GlassTransition.matchedGeometry,
  });

  /// Its box, in the coordinates of the `GlassMerge`.
  final Rect rect;

  /// Corners.
  final double radius, cornerExponent;

  /// How far it has appeared.
  final double presence;

  /// Its colour.
  final Color? tint;

  /// How it comes and goes.
  final GlassTransition transition;
}

/// A shape as it is drawn right now. Internal.
typedef GlassBlob = ({Rect rect, double radius, double exponent, double alpha, Color? tint});

// A spring in logical pixels is done when nothing of it can be seen any more.
SpringValue _spring(double at, {double frequency = 2.6, double damping = 0.8}) =>
    SpringValue(at, frequency: frequency, dampingRatio: damping);

class _Entry {
  _Entry(this.shape, Rect from, double alpha, double content)
    : x = _spring(from.center.dx),
      y = _spring(from.center.dy),
      w = _spring(from.width, damping: 0.86),
      h = _spring(from.height, damping: 0.86),
      radius = _spring(shape.radius, damping: 1),
      alpha = _spring(alpha, frequency: 2.4, damping: 1),
      content = _spring(content, frequency: 1.5, damping: 1);

  GlassMergeShape shape;
  bool gone = false;
  final SpringValue x, y, w, h, radius, alpha, content;

  List<SpringValue> get _lengths => <SpringValue>[x, y, w, h, radius];

  bool get isSettled =>
      _lengths.every((SpringValue s) => s.isSettled) && alpha.isSettled && content.isSettled;

  Rect get rect => Rect.fromCenter(
    center: Offset(x.value, y.value),
    width: math.max(0, w.value),
    height: math.max(0, h.value),
  );

  void aim(Rect to) {
    x.target = to.center.dx;
    y.target = to.center.dy;
    w.target = to.width;
    h.target = to.height;
  }

  void jump(Rect to) {
    x.snapTo(to.center.dx);
    y.snapTo(to.center.dy);
    w.snapTo(to.width);
    h.snapTo(to.height);
  }

  void step(double dt) {
    for (final SpringValue s in _lengths) {
      s.step(dt);
      if ((s.value - s.target).abs() < 0.15 && s.velocity.abs() < 3) {
        s.snapTo(s.target);
      }
    }
    for (final SpringValue s in <SpringValue>[alpha, content]) {
      s.step(dt);
      if ((s.value - s.target).abs() < 0.004 && s.velocity.abs() < 0.05) {
        s.snapTo(s.target);
      }
    }
  }
}

/// How the shapes of a `GlassMerge` move. It holds no widgets and no layers. Internal.
class GlassMergeModel {
  /// A change of place or size beyond this in one frame is a jump, which a spring follows.
  /// Smaller changes are movement that is followed at once: a drag, a scroll, an animation.
  static const double jump = 32;

  /// The distance below which shapes flow into each other.
  double spacing = 0;

  final Map<Object, _Entry> _entries = <Object, _Entry>{};
  bool _synced = false;

  /// Whether nothing moves.
  bool get isSettled => _entries.values.every((_Entry e) => e.isSettled && !e.gone);

  /// Forgets everything. The next shapes are there at once.
  void clear() {
    _entries.clear();
    _synced = false;
  }

  /// Takes over what is there in this frame. With [calm] nothing moves.
  void sync(Map<Object, GlassMergeShape> now, {bool calm = false}) {
    // Who was there before and stays: what a new shape can grow out of, and an old one melt into.
    final List<_Entry> stay = <_Entry>[
      for (final MapEntry<Object, _Entry> e in _entries.entries)
        if (!e.value.gone && now.containsKey(e.key)) e.value,
    ];
    final bool still = calm || !_synced;
    _synced = true;

    _leave(now, stay, calm);

    final List<MapEntry<Object, GlassMergeShape>> born = <MapEntry<Object, GlassMergeShape>>[];
    now.forEach((Object key, GlassMergeShape shape) {
      final _Entry? e = _entries[key];
      if (e == null) {
        born.add(MapEntry<Object, GlassMergeShape>(key, shape));
      } else {
        _change(e, shape, calm);
      }
    });
    if (still) {
      for (final MapEntry<Object, GlassMergeShape> b in born) {
        _entries[b.key] = _Entry(b.value, b.value.rect, 1, 1);
      }
      return;
    }

    // Glass that stays, and what new glass beside it grows out of. One new shape beside another
    // comes out of the same one, so that a whole row can grow out of one button.
    final List<(Rect, Rect)> hosts = <(Rect, Rect)>[
      for (final _Entry e in stay) (e.shape.rect, e.shape.rect),
    ];
    _chain(born, (MapEntry<Object, GlassMergeShape> b) => b.value, hosts, (
      MapEntry<Object, GlassMergeShape> b,
      Rect host,
    ) {
      final Rect to = b.value.rect;
      final double side = math.min(to.shortestSide, host.shortestSide) * 0.7;
      _entries[b.key] =
          _Entry(b.value, Rect.fromCenter(center: host.center, width: side, height: side), 1, 0)
            ..aim(to)
            ..content.target = 1;
    });
    for (final MapEntry<Object, GlassMergeShape> b in born) {
      final GlassMergeShape shape = b.value;
      _entries[b.key] = shape.transition == GlassTransition.identity
          ? _Entry(shape, shape.rect, 1, 1)
          : (_Entry(shape, shape.rect.deflate(shape.rect.shortestSide * 0.12), 0, 0)
              ..aim(shape.rect)
              ..alpha.target = 1
              ..content.target = 1);
    }
  }

  void _leave(Map<Object, GlassMergeShape> now, List<_Entry> stay, bool calm) {
    final List<_Entry> leaving = <_Entry>[];
    _entries.removeWhere((Object key, _Entry e) {
      if (now.containsKey(key)) return false;
      if (calm || e.shape.transition == GlassTransition.identity) return true;
      if (!e.gone) leaving.add(e);
      return false;
    });
    for (final _Entry e in leaving) {
      e
        ..gone = true
        ..content.target = 0;
    }
    final List<(Rect, Rect)> hosts = <(Rect, Rect)>[
      for (final _Entry e in stay) (e.shape.rect, e.shape.rect),
    ];
    _chain(leaving, (_Entry e) => e.shape, hosts, (_Entry e, Rect host) {
      final double side = math.min(e.rect.shortestSide, host.shortestSide) * 0.55;
      e.aim(Rect.fromCenter(center: host.center, width: side, height: side));
    });
    for (final _Entry e in leaving) {
      e
        ..aim(e.rect.deflate(e.rect.shortestSide * 0.12))
        ..alpha.target = 0;
    }
  }

  // Finds for each of [loose] a host within the spacing, directly or through another of them,
  // takes it out of [loose] and hands it on. [hosts] are boxes that can be reached, each with
  // the box of the glass that it stands for.
  void _chain<T>(
    List<T> loose,
    GlassMergeShape Function(T) shape,
    List<(Rect, Rect)> hosts,
    void Function(T, Rect host) join,
  ) {
    while (loose.isNotEmpty) {
      int best = -1;
      Rect? host;
      double near = spacing + 0.5;
      for (int i = 0; i < loose.length; i++) {
        final GlassMergeShape s = shape(loose[i]);
        if (s.transition != GlassTransition.matchedGeometry) continue;
        for (final (Rect box, Rect stands) in hosts) {
          final double d = gap(s.rect, box);
          if (d <= near) {
            best = i;
            host = stands;
            near = d;
          }
        }
      }
      if (best < 0) return;
      final T found = loose.removeAt(best);
      hosts.add((shape(found).rect, host!));
      join(found, host);
    }
  }

  void _change(_Entry e, GlassMergeShape shape, bool calm) {
    final Rect old = e.shape.rect;
    final bool moved = old != shape.rect || e.gone;
    final bool jumps =
        e.gone ||
        !e.isSettled ||
        (old.center - shape.rect.center).distance > jump ||
        (old.width - shape.rect.width).abs() > jump ||
        (old.height - shape.rect.height).abs() > jump;
    final bool reshaped = e.radius.target != shape.radius;
    e
      ..shape = shape
      ..gone = false
      ..alpha.target = 1
      ..content.target = 1
      ..radius.target = shape.radius;
    if (calm || shape.transition == GlassTransition.identity) {
      e
        ..jump(shape.rect)
        ..radius.snapTo(shape.radius)
        ..alpha.snapTo(1)
        ..content.snapTo(1);
    } else if (moved) {
      jumps ? e.aim(shape.rect) : e.jump(shape.rect);
    } else if (reshaped) {
      // Its place is the same, only its corners change.
      e.aim(shape.rect);
    }
  }

  /// The free room between two boxes, 0 if they touch.
  static double gap(Rect a, Rect b) {
    final double x = math.max(0, math.max(a.left - b.right, b.left - a.right));
    final double y = math.max(0, math.max(a.top - b.bottom, b.top - a.bottom));
    return math.sqrt(x * x + y * y);
  }

  /// Moves on by [dt] seconds.
  void step(double dt) {
    _entries.removeWhere((_, _Entry e) {
      e.step(dt);
      // Shapes that melted are hidden in their neighbour, faded ones cannot be seen.
      return e.gone && e._lengths.every((SpringValue s) => s.isSettled) && e.alpha.isSettled;
    });
  }

  /// The shapes as they are drawn now, those that are leaving included.
  List<GlassBlob> get blobs => <GlassBlob>[
    for (final _Entry e in _entries.values)
      (
        rect: e.rect,
        radius: math.max(0, e.radius.value),
        exponent: e.shape.cornerExponent,
        alpha: (e.alpha.value * e.shape.presence).clamp(0.0, 1.0),
        tint: e.shape.tint,
      ),
  ];

  /// How far the content of the shape [key] is from its place, how big and how visible it is.
  ({Offset shift, double scale, double opacity})? follow(Object key) {
    final _Entry? e = _entries[key];
    if (e == null) return null;
    final Rect to = e.shape.rect;
    final double scale = to.isEmpty
        ? 1
        : math.min(e.w.value / to.width, e.h.value / to.height).clamp(0.4, 1.15);
    return (
      shift: e.rect.center - to.center,
      scale: scale,
      opacity: e.content.value.clamp(0.0, 1.0),
    );
  }
}
