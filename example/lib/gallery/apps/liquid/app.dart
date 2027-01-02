/// Liquid: drops of clear glass that float, answer to the finger and to how the device leans,
/// and flow together into a home screen, a player and controls.
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' hide Simulation;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../../design/tokens.dart' hide Type;
import '../shared.dart';
import 'background.dart';
import 'content.dart';
import 'scenes.dart';
import 'simulation.dart';
import 'tilt.dart';
import 'warm.dart';

/// How long the tour stays in a scene, in seconds.
const double tourStay = 4.6;

/// The glass of Liquid, from that of the theme: clear and curved, with a strong rim and
/// some colour in it.
GlassOpticalSpec liquidGlass(GlassOpticalSpec base) => base.copyWith(
  blurSigma: 2.5,
  rimBlurSigma: 0.6,
  clearWidth: 26,
  edgeWidth: 52,
  edgeBend: 104,
  prism: 0.6,
  split: 0.25,
  tint: -0.08,
  rimStrength: 1.35,
  rimWidth: 1.4,
  gloss: 0.3,
  innerDark: 0.45,
  shadowOpacity: 0.34,
  shadowSize: 60,
  shadowOffsetY: 26,
);

/// The blur behind the cards of a screen, enough for text over the large letters behind.
const double cardBlur = 8;

// Without a touch and with the tour stopped, the water comes to rest after this long.
const double _restAfter = 45;

class LiquidApp extends StatefulWidget {
  const LiquidApp({super.key, this.touring = true, this.scene = Scene.drops});

  /// Whether the tour of the scenes runs until a touch.
  final bool touring;

  /// Where it starts.
  final Scene scene;

  @override
  State<LiquidApp> createState() => LiquidAppState();
}

class LiquidAppState extends State<LiquidApp>
    with SingleTickerProviderStateMixin {
  final LiquidModel model = LiquidModel();

  /// The water; there once the room is known.
  Simulation? simulation;

  late final Ticker _ticker = createTicker(_tick);
  late bool touring = widget.touring;

  // Counts the frames that the water moved, and the seconds of the moving things.
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  final ValueNotifier<double> _time = ValueNotifier<double>(2);
  final GlassLight _light = GlassLight();
  final FocusNode _node = FocusNode(debugLabel: 'liquid');
  final List<_PieceState> _pieces = <_PieceState>[
    for (int i = 0; i < pieceCount; i++) _PieceState(),
  ];

  // Kept, so that a change of scene does not lay out its letters anew.
  LiquidBackground? _background;

  Duration _last = Duration.zero;
  double _toured = 0;
  double _idle = 0;
  Size _size = Size.zero;
  double _top = 64, _bottom = 16;
  bool _calm = false;
  bool _looking = false;

  // The finger.
  int? _held, _pulled, _torn;
  Offset _down = Offset.zero;
  Offset? _hover;
  Duration _hovered = Duration.zero;

  void Function()? _untilt;
  bool _tiltAsked = false;

  Scene get scene => model.scene.value;

  @override
  void initState() {
    super.initState();
    model.scene.value = widget.scene;
    if (!tiltNeedsAsk) _listen();
    model.playing.addListener(_wakeUp);
  }

  void _wakeUp() {
    _idle = 0;
    simulation?.wake();
    _run();
  }

  void _listen() {
    _untilt = listenTilt((double x, double y) {
      simulation
        ?..gravityX = x * 700
        ..gravityY = y * 700
        ..wake();
      _light.lean = x * 0.9;
      _run();
    });
  }

  @override
  void dispose() {
    _untilt?.call();
    _ticker.dispose();
    _frame.dispose();
    _time.dispose();
    _node.dispose();
    _background?.dispose();
    model.dispose();
    for (final _PieceState p in _pieces) {
      p.dispose();
    }
    super.dispose();
  }

  void _run() {
    if (!_calm && !_ticker.isActive && mounted) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration now) {
    final double dt = math.max(0, (now - _last).inMicroseconds / 1e6);
    _last = now;
    final Simulation? sim = simulation;
    if (sim == null) return;
    final double step = math.min(dt, 0.1);
    if (touring) {
      _toured += step;
      if (_toured >= tourStay) {
        _show(Scene.values[(scene.index + 1) % Scene.values.length]);
      }
    } else {
      _idle += step;
    }
    sim
      ..ambient =
          _idle < _restAfter || scene == Scene.player && model.playing.value
      ..beat = scene == Scene.player && model.playing.value ? 1 : 0
      ..advance(dt);
    if (model.playing.value && scene == Scene.player) {
      final double length = tracks[model.track.value].$3;
      model.position.value = (model.position.value + step) % length;
    }
    _time.value += step;
    _light.step(step);
    _sync();
    if (sim.isAsleep) _ticker.stop();
  }

  // Hands what moved to the layout and the pieces.
  void _sync() {
    final Simulation sim = simulation!;
    for (int i = 0; i < pieceCount; i++) {
      _pieces[i].take(sim.bodies[i]);
    }
    _frame.value++;
  }

  Layout _layout() => layoutScene(scene, _size, top: _top, bottom: _bottom);

  void _fit(Size size, double top, double bottom, bool calm) {
    final bool first = simulation == null;
    final bool changed =
        size != _size || top != _top || bottom != _bottom || calm != _calm;
    if (!first && !changed) return;
    _size = size;
    _top = top;
    _bottom = bottom;
    _calm = calm;
    final Layout layout = _layout();
    final Simulation sim = simulation ??= Simulation(
      width: size.width,
      height: size.height,
      goals: layout.goals,
    );
    sim
      ..width = size.width
      ..height = pillRect(size, bottom: bottom).top - 6
      ..ceiling = top - 8;
    if (!first) sim.aim(layout.goals, calm: true);
    for (int i = 0; i < pieceCount; i++) {
      _pieces[i].take(sim.bodies[i], now: true);
    }
    if (calm) {
      _ticker.stop();
      touring = false;
    } else {
      _run();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _frame.value++;
    });
  }

  void _show(Scene to) {
    _toured = 0;
    if (to == scene) return;
    model.scene.value = to;
    final Simulation sim = simulation!;
    _held = _pulled = _torn = null;
    sim.aim(_layout().goals, calm: _calm);
    if (_calm) _sync();
    setState(() {});
    _run();
  }

  /// Goes to [to], because someone asked for it.
  void go(Scene to) {
    _touched();
    _show(to);
  }

  // Any touch ends the tour.
  void _touched() {
    _idle = 0;
    if (touring) setState(() => touring = false);
    simulation?.wake();
    _run();
  }

  void _tour() {
    setState(() => touring = !touring);
    _idle = 0;
    _toured = tourStay - 1.2;
    _run();
  }

  void _stirAll() {
    _touched();
    simulation!.ripple(_size.width / 2, _size.height / 2, strength: 700);
  }

  void _toggle(String name, BuildContext from) {
    _touched();
    final Set<String> lit = <String>{...model.lit.value};
    final bool on = !lit.remove(name);
    if (on) lit.add(name);
    model.lit.value = lit;
    final RenderObject? box = from.findRenderObject();
    final RenderObject? stage = context.findRenderObject();
    final int? drop = _spare();
    if (_calm || drop == null || box is! RenderBox || stage is! RenderBox) {
      return;
    }
    final Offset a = box.localToGlobal(
      box.size.center(Offset.zero),
      ancestor: stage,
    );
    final Body to = simulation!.bodies[3];
    final Offset b = Offset(to.goal.x, to.goal.y);
    final (Offset start, Offset end) = on ? (a, b) : (b, a);
    simulation!.errand(drop, (start.dx, start.dy), (end.dx, end.dy));
  }

  // A drop that a screen does not need for a card.
  int? _spare() {
    int? best;
    for (final Body b in simulation!.bodies) {
      if (b.goal.loose || b.goal.content != 0 || b.loose) continue;
      if (best == null || b.goal.width < simulation!.bodies[best].goal.width) {
        best = b.index;
      }
    }
    return best;
  }

  void _pointerDown(PointerDownEvent e) {
    _node.requestFocus();
    _touched();
    if (_looking) setState(() => _looking = false);
    _down = e.localPosition;
    final Simulation sim = simulation!;
    final int? i = sim.pieceAt(_down.dx, _down.dy, slack: 4);
    if (i != null && !_calm) sim.dent(i);
  }

  void _pointerHover(PointerHoverEvent e) {
    final Simulation? sim = simulation;
    if (sim == null || _calm) return;
    final double dt = (e.timeStamp - _hovered).inMicroseconds / 1e6;
    final Offset v = _hover == null || dt <= 0.001 || dt > 0.2
        ? Offset.zero
        : (e.localPosition - _hover!) / dt;
    _hover = e.localPosition;
    _hovered = e.timeStamp;
    sim.stir(e.localPosition.dx, e.localPosition.dy, v.dx, v.dy);
    // On a desktop the pointer leans the water and the light a little.
    final double side = e.localPosition.dx / _size.width - 0.5;
    sim
      ..gravityX = side * 70
      ..gravityY = (e.localPosition.dy / _size.height - 0.5) * 70;
    _light.lean = side * 1.1;
    _run();
  }

  void _tapUp(TapUpDetails d) {
    if (_calm) return;
    final Offset p = d.localPosition;
    final Simulation sim = simulation!;
    final int? i = sim.pieceAt(p.dx, p.dy);
    if (i == null || sim.bodies[i].loose) {
      sim.ripple(p.dx, p.dy, strength: i == null ? 520 : 240);
    }
  }

  void _panStart(DragStartDetails d) {
    if (_calm) return;
    final Simulation sim = simulation!;
    final int? i = sim.pieceAt(_down.dx, _down.dy);
    if (i == null) return;
    if (sim.bodies[i].loose) {
      _held = i;
      sim.hold(i, d.localPosition.dx, d.localPosition.dy);
    } else {
      _pulled = i;
    }
  }

  void _panUpdate(DragUpdateDetails d) {
    if (_calm) return;
    final Simulation sim = simulation!;
    final Offset p = d.localPosition;
    if (_held case final int i) {
      sim.drag(i, p.dx, p.dy);
    } else if (_torn case final int i) {
      sim.drag(i, p.dx, p.dy);
    } else if (_pulled case final int i) {
      final Offset by = p - _down;
      sim.pull(i, by.dx, by.dy);
      final Body b = sim.bodies[i];
      // Pulled hard and out of the shape, a drop tears off.
      if (by.distance > 110 &&
          b.goal.content != Content.tabs.index &&
          !b.contains(p.dx, p.dy, 12)) {
        final int? j = _spare();
        if (j != null) {
          _torn = j;
          sim
            ..tear(j, p.dx, p.dy)
            ..release(i);
        }
      }
    } else {
      final Offset v = d.delta * 60;
      sim.stir(p.dx, p.dy, v.dx, v.dy);
    }
    _run();
  }

  void _panEnd([Velocity velocity = Velocity.zero]) {
    final Simulation? sim = simulation;
    if (sim == null) return;
    final Offset v = velocity.pixelsPerSecond;
    if (_held case final int i) sim.fling(i, v.dx, v.dy);
    if (_torn case final int j) {
      final Body from = sim.bodies[_pulled!];
      // It flows home and is taken in.
      final Body drop = sim.bodies[j];
      if (drop.goal.width <= 24) {
        drop.goal = Goal(x: from.goal.x, y: from.goal.y, width: 24, height: 24);
      }
      sim.sendHome(j);
    } else if (_pulled case final int i) {
      sim.release(i);
    }
    _held = _pulled = _torn = null;
    _run();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final int i = <LogicalKeyboardKey>[
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
    ].indexOf(event.logicalKey);
    if (i >= 0) {
      go(Scene.values[i]);
    } else if (event.logicalKey == LogicalKeyboardKey.escape) {
      go(Scene.drops);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  GlassOpticalSpec _spec(BuildContext context) {
    final GlassOpticalSpec? look = AppLook.of(context)?.spec;
    if (look == null) return liquidGlass(AppleTheme.of(context).glass);
    // The cards stay dark enough for white text under a milky look.
    return look.copyWith(tint: math.min(look.tint, 0.08));
  }

  @override
  Widget build(BuildContext context) => AppSurface(
    brightness: Brightness.dark,
    child: Focus(
      focusNode: _node,
      onKeyEvent: _key,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) {
          final EdgeInsets safe = MediaQuery.paddingOf(context);
          final double ratio = MediaQuery.devicePixelRatioOf(context);
          if (_background?.pixelRatio != ratio) {
            _background?.dispose();
            _background = LiquidBackground(_time, pixelRatio: ratio);
          }
          _fit(
            room.biggest,
            safe.top + 66,
            math.max(16, safe.bottom),
            MediaQuery.disableAnimationsOf(context),
          );
          return ClipRect(
            child: WarmLiquid(
              blur: cardBlur,
              child: GlassLayerGroup(
                light: _light,
                shareBackdrop: false,
                child: GlassScene(
                  background: RepaintBoundary(
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _background,
                    ),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      _water(context),
                      if (_looking)
                        if (AppLook.of(context)?.picker
                            case final WidgetBuilder picker)
                          Positioned(
                            left: 12,
                            right: 12,
                            top: safe.top + 64,
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 520,
                                ),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: const Color(0xF2121216),
                                    borderRadius: BorderRadius.circular(
                                      Round.stage,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(Gap.xs),
                                    child: picker(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      Positioned(
                        top: safe.top + 10,
                        left: 12,
                        right: 12,
                        child: _bar(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _water(BuildContext context) => Listener(
    onPointerDown: _pointerDown,
    onPointerHover: _pointerHover,
    child: RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: <Type, GestureRecognizerFactory>{
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              TapGestureRecognizer.new,
              (TapGestureRecognizer r) => r.onTapUp = _tapUp,
            ),
        PanGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
              PanGestureRecognizer.new,
              (PanGestureRecognizer r) => r
                // Before the page around it takes the drag as a scroll.
                ..gestureSettings = const DeviceGestureSettings(touchSlop: 6)
                ..onStart = _panStart
                ..onUpdate = _panUpdate
                ..onEnd = ((DragEndDetails d) => _panEnd(d.velocity))
                ..onCancel = _panEnd,
            ),
      },
      child: TweenAnimationBuilder<double>(
        // Soft behind the cards, clear in the drops.
        tween: Tween<double>(end: scene == Scene.drops ? 0 : 1),
        duration: _calm ? Duration.zero : Motion.page,
        builder: (BuildContext context, double soft, Widget? child) {
          final GlassOpticalSpec spec = _spec(context);
          return GlassMerge(
            // Drops reach further for each other than the shapes of a screen.
            spacing: scene == Scene.drops ? 24 : 16,
            spec: spec.copyWith(
              blurSigma:
                  spec.blurSigma +
                  math.max(0, cardBlur - spec.blurSigma) * soft,
            ),
            tint: AppLook.of(context)?.tint,
            thickness: 150,
            child: child!,
          );
        },
        child: CustomMultiChildLayout(
          delegate: _Water(this),
          children: <Widget>[
            // The pill last, so that it is on top.
            for (int i = pieceCount - 1; i >= 0; i--)
              LayoutId(id: i, key: ValueKey<int>(i), child: _Piece(this, i)),
          ],
        ),
      ),
    ),
  );

  Widget _bar(BuildContext context) {
    final VoidCallback? back = AppHost.backOf(context);
    final AppLook? look = AppLook.of(context);
    Widget button(
      IconData icon,
      String label,
      VoidCallback onPressed, {
      String? text,
    }) => GlassSurface(
      borderRadius: Round.pill,
      tint: const Color(0x660B0A22),
      child: text == null
          ? RoundButton(
              icon: icon,
              label: label,
              onPressed: onPressed,
              color: ink,
            )
          : GlassPressable(
              onPressed: onPressed,
              semanticsLabel: label,
              radius: Round.pill,
              padding: const EdgeInsets.symmetric(horizontal: Gap.s),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: 18, color: ink),
                  const SizedBox(width: 6),
                  ExcludeSemantics(
                    child: Text(text, style: type(13, weight: 600, color: ink)),
                  ),
                ],
              ),
            ),
    );
    return Row(
      children: <Widget>[
        if (back != null)
          button(Icons.arrow_back_rounded, 'Back to the examples', back),
        const Spacer(),
        if (tiltNeedsAsk && !_tiltAsked) ...<Widget>[
          button(
            Icons.screen_rotation_rounded,
            'Tilt to move the drops',
            () async {
              if (await askTilt() && mounted) {
                _listen();
                setState(() => _tiltAsked = true);
              }
            },
            text: 'Tilt',
          ),
          const SizedBox(width: Gap.xs),
        ],
        if (scene == Scene.drops && !_calm) ...<Widget>[
          button(Icons.waves_rounded, 'Stir the drops', _stirAll),
          const SizedBox(width: Gap.xs),
        ],
        if (!_calm)
          button(
            touring ? Icons.pause_rounded : Icons.play_arrow_rounded,
            touring ? 'Stop the tour' : 'Play tour',
            _tour,
            text: touring ? 'Touring' : 'Play tour',
          ),
        if (look?.picker != null) ...<Widget>[
          const SizedBox(width: Gap.xs),
          button(Icons.palette_outlined, 'Change the look', () {
            _touched();
            setState(() => _looking = !_looking);
          }),
        ],
      ],
    );
  }
}

// What of a piece asks for a new build: what it is, not where it is.
class _PieceState {
  final ValueNotifier<(Goal?, Content, Size)> shape =
      ValueNotifier<(Goal?, Content, Size)>((null, Content.none, Size.zero));
  // Corners, in steps, so that they only ask for a build while a shape forms.
  final ValueNotifier<(double, double)> corners =
      ValueNotifier<(double, double)>((999, 2));
  final ValueNotifier<double> reveal = ValueNotifier<double>(1);
  final ValueNotifier<bool> there = ValueNotifier<bool>(true);

  void take(Body b, {bool now = false}) {
    final Content content = Content.values[b.content];
    final (Goal? goal, Content had, Size box) = shape.value;
    final bool mine = b.content == b.goal.content;
    final Size size = mine ? Size(b.goal.width, b.goal.height) : box;
    if (now || goal != b.goal || had != content || box != size) {
      shape.value = (b.goal, content, size);
    }
    final double round = math.min(b.width, b.height) / 2;
    final double radius = b.radius;
    corners.value = radius >= round - 1
        ? (999, 2)
        : ((radius / 3).round() * 3, b.shaped > 0.7 ? b.goal.exponent : 2);
    final double r = (b.reveal * 100).round() / 100;
    reveal.value = r;
    there.value = r > 0.5;
  }

  void dispose() {
    shape.dispose();
    corners.dispose();
    reveal.dispose();
    there.dispose();
  }
}

class _Water extends MultiChildLayoutDelegate {
  _Water(this.app) : super(relayout: app._frame);

  final LiquidAppState app;

  @override
  void performLayout(Size size) {
    final Simulation sim = app.simulation!;
    for (int i = 0; i < pieceCount; i++) {
      final Body b = sim.bodies[i];
      final double w = b.width, h = b.height;
      layoutChild(i, BoxConstraints.tightFor(width: w, height: h));
      positionChild(i, Offset(b.x - w / 2, b.y - h / 2));
    }
  }

  @override
  bool shouldRelayout(_Water old) => false;
}

class _Piece extends StatelessWidget {
  const _Piece(this.app, this.index);

  final LiquidAppState app;
  final int index;

  @override
  Widget build(BuildContext context) {
    final _PieceState state = app._pieces[index];
    return ValueListenableBuilder<(Goal?, Content, Size)>(
      valueListenable: state.shape,
      builder: (BuildContext context, (Goal?, Content, Size) shape, _) {
        final (Goal? goal, Content content, Size size) = shape;
        final Size least = smallest(content);
        final Size box = Size(
          math.max(size.width, least.width),
          math.max(size.height, least.height),
        );
        final Widget child = content == Content.none
            ? const SizedBox.expand()
            : OverflowBox(
                minWidth: size.width,
                maxWidth: size.width,
                minHeight: size.height,
                maxHeight: size.height,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox.fromSize(
                    size: box,
                    child: Reveal(
                      value: state.reveal,
                      child: ValueListenableBuilder<bool>(
                        valueListenable: state.there,
                        child: KeyedSubtree(
                          key: ValueKey<Content>(content),
                          child: buildContent(
                            content,
                            app.model,
                            go: app.go,
                            toggle: app._toggle,
                            time: app._time,
                          ),
                        ),
                        builder:
                            (BuildContext context, bool there, Widget? child) =>
                                IgnorePointer(
                                  ignoring: !there,
                                  child: ExcludeFocus(
                                    excluding: !there,
                                    child: ExcludeSemantics(
                                      excluding: !there,
                                      child: child,
                                    ),
                                  ),
                                ),
                      ),
                    ),
                  ),
                ),
              );
        return TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: Color(goal?.tint ?? 0)),
          duration: app._calm ? Duration.zero : Motion.page,
          child: child,
          builder: (BuildContext context, Color? tint, Widget? child) =>
              ValueListenableBuilder<(double, double)>(
                valueListenable: state.corners,
                child: child,
                builder:
                    (
                      BuildContext context,
                      (double, double) corners,
                      Widget? child,
                    ) => GlassSurface(
                      glassId: index,
                      borderRadius: corners.$1,
                      cornerExponent: corners.$2,
                      tint: tint == null || tint.a == 0 ? null : tint,
                      child: child!,
                    ),
              ),
        );
      },
    );
  }
}
