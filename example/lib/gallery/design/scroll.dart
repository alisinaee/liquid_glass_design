/// The one scroll behaviour of the site: a mouse wheel glides on a spring, trackpads and touch
/// keep their own 1:1 movement, and keys and links glide like the wheel.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'probe_stub.dart' if (dart.library.js_interop) 'probe_web.dart';

// What moved the last scroll signal. It is seen before the scroll view is asked to move.
bool _fine = false;
bool _routed = false;

void _watch(PointerEvent e) {
  if (e is! PointerScrollEvent) return;
  // Trackpads and high resolution wheels move in many small steps by themselves.
  _fine = e.kind == PointerDeviceKind.trackpad || e.scrollDelta.dy.abs() < 24;
}

/// A critically damped spring with a response of 0.28 s.
final SpringDescription _glide = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: math.pow(2 * math.pi / 0.28, 2).toDouble(),
);

/// A spring that can be given a new target while it runs. Starting over instead would
/// hold the page for one frame at every turn of the wheel.
class _GlideSimulation extends Simulation {
  _GlideSimulation(double from, this.target, double speed)
    : _spring = _toward(from, target, speed),
      super(tolerance: _within);

  static const Tolerance _within = Tolerance(distance: 0.3, velocity: 5);

  static SpringSimulation _toward(double from, double to, double speed) =>
      ScrollSpringSimulation(_glide, from, to, speed, tolerance: _within);

  double target;
  SpringSimulation _spring;
  double _start = 0;
  double _now = 0;

  void retarget(double to) {
    final double t = _now - _start;
    final double at = _spring.x(t);
    final double speed = _spring.dx(t);
    // A turn the other way starts from rest, so that it is felt at once.
    _spring = _toward(at, to, speed * (to - at) < 0 ? 0 : speed);
    _start = _now;
    target = to;
  }

  @override
  double x(double time) {
    _now = time;
    return _spring.x(time - _start);
  }

  @override
  double dx(double time) => _spring.dx(time - _start);

  @override
  bool isDone(double time) => _spring.isDone(time - _start);
}

class _GlideActivity extends BallisticScrollActivity {
  _GlideActivity(
    ScrollActivityDelegate delegate,
    this.simulation,
    TickerProvider vsync,
  ) : // What passes under a resting pointer does not react to it while the page glides.
      super(delegate, simulation, vsync, true);

  final _GlideSimulation simulation;

  double get target => simulation.target;
  final Completer<void> _done = Completer<void>();

  Future<void> get done => _done.future;

  // A list that learns its length on the way must not end the glide.
  @override
  void applyNewDimensions() {}

  @override
  void dispose() {
    _done.complete();
    super.dispose();
  }
}

/// The label of the scroll view of a page.
const String pageScroll = 'page';

class SmoothScrollPosition extends ScrollPositionWithSingleContext {
  SmoothScrollPosition({
    required super.physics,
    required super.context,
    super.oldPosition,
    super.initialPixels,
    super.keepScrollOffset,
    super.debugLabel,
  });

  @override
  void notifyListeners() {
    // Only the pages report, not the lists inside them.
    if (debugLabel == pageScroll) reportScroll(pixels);
    super.notifyListeners();
  }

  bool get _calm =>
      MediaQuery.maybeDisableAnimationsOf(context.notificationContext!) ??
      false;

  /// Glides to [target] on a spring, from the speed it has now.
  Future<void> glideTo(double target) {
    final double to = target.clamp(minScrollExtent, maxScrollExtent);
    if (_calm) {
      jumpTo(to);
      return Future<void>.value();
    }
    final ScrollActivity? now = activity;
    if (now is _GlideActivity) {
      now.simulation.retarget(to);
      return now.done;
    }
    if ((to - pixels).abs() < 0.5) return Future<void>.value();
    final double speed = now?.velocity ?? 0;
    final _GlideActivity glide = _GlideActivity(
      this,
      _GlideSimulation(pixels, to, speed * (to - pixels) < 0 ? 0 : speed),
      context.vsync,
    );
    beginActivity(glide);
    return glide.done;
  }

  @override
  void pointerScroll(double delta) {
    if (delta == 0 || _fine || _calm) {
      super.pointerScroll(delta);
      return;
    }
    final ScrollActivity? now = activity;
    // Turning on adds to where it was going.
    final double from =
        now is _GlideActivity && (now.target - pixels) * delta > 0
        ? now.target
        : pixels;
    updateUserScrollDirection(
      delta < 0 ? ScrollDirection.forward : ScrollDirection.reverse,
    );
    glideTo(from + delta);
  }

  // Keys, `ensureVisible` and links to a section.
  @override
  Future<void> moveTo(
    double to, {
    Duration? duration,
    Curve? curve,
    bool? clamp = true,
  }) {
    if (duration == null || duration == Duration.zero) {
      jumpTo(to.clamp(minScrollExtent, maxScrollExtent));
      return Future<void>.value();
    }
    final ScrollActivity? now = activity;
    // A key held down adds up, like the wheel.
    final double add =
        now is _GlideActivity && (now.target - pixels) * (to - pixels) > 0
        ? now.target - pixels
        : 0;
    return glideTo(to + add);
  }
}

/// A controller whose positions glide.
class SmoothScrollController extends ScrollController {
  SmoothScrollController({super.initialScrollOffset, super.debugLabel}) {
    if (!_routed) {
      _routed = true;
      GestureBinding.instance.pointerRouter.addGlobalRoute(_watch);
    }
  }

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => SmoothScrollPosition(
    physics: physics,
    context: context,
    initialPixels: initialScrollOffset,
    keepScrollOffset: keepScrollOffset,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
  );
}

/// Soft ends for touch, and no scrollbar glow.
class SiteScrollBehavior extends MaterialScrollBehavior {
  const SiteScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: RangeMaintainingScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// Home, End, Page Up, Page Down, Space and the arrows for the page under it.
class ScrollKeys extends StatelessWidget {
  const ScrollKeys({super.key, required this.controller, required this.child});

  final ScrollController controller;
  final Widget child;

  void _by(double Function(ScrollPosition) to) {
    if (!controller.hasClients) return;
    final ScrollPosition p = controller.position;
    p.moveTo(
      math.max(p.minScrollExtent, to(p)),
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  Widget build(BuildContext context) {
    double page(ScrollPosition p) => p.viewportDimension * 0.85;
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.home): () =>
            _by((ScrollPosition p) => p.minScrollExtent),
        const SingleActivator(LogicalKeyboardKey.end): () =>
            _by((ScrollPosition p) => p.maxScrollExtent),
        const SingleActivator(LogicalKeyboardKey.pageDown): () =>
            _by((ScrollPosition p) => p.pixels + page(p)),
        const SingleActivator(LogicalKeyboardKey.pageUp): () =>
            _by((ScrollPosition p) => p.pixels - page(p)),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _by((ScrollPosition p) => p.pixels + 80),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _by((ScrollPosition p) => p.pixels - 80),
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}
