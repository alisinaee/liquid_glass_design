/// Studio: a short film about one set of glass, in a black and white studio, that the viewer
/// can take over at any moment.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../../design/tokens.dart' hide Type;
import '../liquid/tilt.dart';
import '../shared.dart';
import 'content.dart';
import 'controls.dart';
import 'controls_on_glass.dart';
import 'film.dart';
import 'look.dart';
import 'rig.dart';

export 'controls.dart' show StudioSet;
export 'rig.dart' show LampMode, Rig;

/// The glass of Studio, from that of the theme.
GlassOpticalSpec studioGlass(GlassOpticalSpec base) => base.copyWith(
  blurSigma: 3,
  rimBlurSigma: 0.6,
  clearWidth: 30,
  edgeWidth: 48,
  edgeBend: 96,
  prism: 0.55,
  split: 0.18,
  tint: -0.05,
  rimStrength: 1.1,
  rimWidth: 1.2,
  gloss: 0.22,
  innerDark: 0.35,
  shadowOpacity: 0.34,
  shadowSize: 60,
  shadowOffsetY: 24,
);

// The controls leave after the pointer has rested this long over a playing film.
const double _rests = 2.6;

class _Spring {
  _Spring(this.value, [this.frequency = 1.1, this.damping = 1])
    : target = value;

  double value, target, velocity = 0;
  final double frequency, damping;

  bool get moving => (value - target).abs() > 0.001 || velocity.abs() > 0.005;

  void step(double dt) {
    final double w = frequency * 2 * math.pi;
    // Small steps, which stay stable after a dropped frame.
    for (double left = dt; left > 0; left -= 1 / 120) {
      final double h = math.min(left, 1 / 120);
      velocity += (w * w * (target - value) - 2 * damping * w * velocity) * h;
      value += velocity * h;
    }
    if (!moving) snap(target);
  }

  void snap(double to) {
    value = target = to;
    velocity = 0;
  }
}

class StudioApp extends StatefulWidget {
  const StudioApp({super.key, this.playing = true, this.from = 0});

  /// Whether the film runs from the start.
  final bool playing;

  /// The second it starts at.
  final double from;

  @override
  State<StudioApp> createState() => StudioAppState();
}

class StudioAppState extends State<StudioApp>
    with SingleTickerProviderStateMixin
    implements Parts {
  /// The viewer's settings of lamps and parts.
  @override
  final Rig rig = Rig();

  @override
  final ValueNotifier<Readout> readout = ValueNotifier<Readout>((
    kelvin: 5600,
    iris: 'f 2.8',
    fill: true,
    sequence: false,
    mode: LampMode.orbit,
  ));

  @override
  Listenable get frame => _frame;

  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  final GlassLight _light = GlassLight(angleDegrees: 248);
  final FocusNode _node = FocusNode(debugLabel: 'studio');

  /// What is on the screen, for the painters and for tests.
  @override
  final Scene shown = Scene(Stage(const Size(390, 844)));

  /// The second of the film.
  late double time = widget.from;

  late final ValueNotifier<bool> playing = ValueNotifier<bool>(widget.playing);

  /// Whether the viewer has the studio.
  bool get taken => _free.target == 1;

  /// The set that the viewer has, or that the film showed last.
  late final ValueNotifier<StudioSet> chosenSet = ValueNotifier<StudioSet>(
    StudioSet.noir,
  );

  /// Where the viewer has put the lamps, and pushed the pieces.
  final List<double> lamps = <double>[-44, 96, 140];
  final List<Offset> offsets = List<Offset>.filled(pieceCount, Offset.zero);
  final List<Offset> _speeds = List<Offset>.filled(pieceCount, Offset.zero);

  final _Spring _free = _Spring(0, 0.9);
  final _Spring _day = _Spring(0, 0.75);
  final _Spring _neon = _Spring(0, 0.75);
  // With weight, and a little past where it is going.
  final _Spring _leanX = _Spring(0, 0.8, 0.72);
  final _Spring _leanY = _Spring(0, 0.8, 0.72);
  final _Spring _bar = _Spring(1, 1.6);
  final _Spring _fill = _Spring(1, 1.6);
  final ValueNotifier<NeonState> _neonLight = ValueNotifier<NeonState>((
    cyan: 0,
    pink: 0,
    amber: 0,
    origin: Offset.zero,
    scale: 1,
    wide: false,
  ));

  // The pointers that a control on a piece has for itself, and where the pointer is.
  final Set<int> _claimed = <int>{};
  Offset? _pointed;

  // What asks for a new build, each only when it changes.
  final ValueNotifier<(int, int, int, int, int)> _glass =
      ValueNotifier<(int, int, int, int, int)>((22, 0, 0, 0, 0));
  final ValueNotifier<(int, double, bool, bool)> _caption =
      ValueNotifier<(int, double, bool, bool)>((0, 0, false, false));
  final ValueNotifier<double> _barShown = ValueNotifier<double>(1);
  final List<_PieceState> _pieces = <_PieceState>[
    for (int i = 0; i < pieceCount; i++) _PieceState(),
  ];

  Duration _last = Duration.zero;
  double _idle = 0;
  bool _calm = false;
  bool _wide = false;
  double _top = 0, _bottom = 0;
  bool _scrubbing = false, _wasPlaying = false;
  bool _looking = false;
  int? _lamp, _held;
  void Function()? _untilt;
  bool _tiltAsked = false;

  @override
  void initState() {
    super.initState();
    if (!tiltNeedsAsk) _listen();
    StudioAssets.load().then((_) {
      if (mounted) _refresh();
    });
  }

  void _listen() => _untilt = listenTilt((double x, double y) {
    if (_calm) return;
    _leanX.target = x;
    _leanY.target = y;
    _run();
  });

  @override
  void dispose() {
    _untilt?.call();
    _ticker.dispose();
    _node.dispose();
    for (final ChangeNotifier n in <ChangeNotifier>[
      _frame,
      playing,
      chosenSet,
      _glass,
      _caption,
      _barShown,
      readout,
      _neonLight,
    ]) {
      n.dispose();
    }
    for (final _PieceState p in _pieces) {
      p.dispose();
    }
    super.dispose();
  }

  void _run() {
    if (!mounted) return;
    if (_calm) {
      _settle();
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  // Without movement: every spring is where it wants to be.
  void _settle() {
    for (final _Spring s in <_Spring>[_free, _day, _neon, _bar, _fill]) {
      s.snap(s.target);
    }
    _leanX.snap(0);
    _leanY.snap(0);
    _light.step(10);
    _refresh();
  }

  void _tick(Duration now) {
    final double dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = now;
    if (playing.value && !_scrubbing) {
      time = (time + dt) % filmLength;
      _idle += dt;
    }
    _bar.target = playing.value && _idle > _rests && !_looking ? 0 : 1;
    for (final _Spring s in <_Spring>[
      _free,
      _day,
      _neon,
      _leanX,
      _leanY,
      _bar,
      _fill,
    ]) {
      s.step(dt);
    }
    if (taken) _lampsMove(dt);
    final bool flying = _drift(dt);
    _refresh(dt);
    final bool resting =
        !playing.value &&
        !flying &&
        _held == null &&
        !(taken && rig.moving) &&
        !<_Spring>[
          _fill,
          _free,
          _day,
          _neon,
          _leanX,
          _leanY,
          _bar,
        ].any((_Spring s) => s.moving) &&
        _idle > 1;
    if (!playing.value) _idle += dt;
    if (resting) _ticker.stop();
  }

  void _lampsMove(double dt) {
    rig.step(dt);
    final Offset? at = _pointed;
    if (rig.mode == LampMode.follow && at != null && _lamp == null) {
      // The key lamp goes after the pointer along its rail, with weight.
      final Stage stage = shown.stage;
      final double to = stage.angleOf(stage.toDesign(at));
      lamps[0] += ((to - lamps[0] + 540) % 360 - 180) * math.min(1, dt * 4);
    }
  }

  // How far the mode and the sequence have turned lamp [i] from where it was put.
  double _turned(int i) => rig.turn + sequenceTurn(i, rig.sequence);

  // Thrown pieces slide and bounce off the walls; with the film they find their places again.
  bool _drift(double dt) {
    bool moving = false;
    final Stage stage = shown.stage;
    final FilmFrame f = filmAt(time, wide: _wide);
    for (int i = 0; i < pieceCount; i++) {
      if (i == _held) continue;
      Offset at = offsets[i], v = _speeds[i];
      if (!taken) {
        v += (-at * 30 - v * 11) * dt;
      } else {
        v *= math.exp(-2.6 * dt);
      }
      at += v * dt;
      if (taken) {
        final Pose pose = _pose(f, i);
        final Offset home = stage.toScreen(Offset(pose.x, pose.y));
        final Offset p = home + at;
        final double x = p.dx.clamp(24, stage.size.width - 24);
        final double y = p.dy.clamp(_top + 30, stage.size.height - 110);
        if (x != p.dx) v = Offset(-v.dx * 0.6, v.dy);
        if (y != p.dy) v = Offset(v.dx, -v.dy * 0.6);
        at += Offset(x, y) - p;
      }
      if (v.distance < 2 && (taken || at.distance < 0.3)) {
        v = Offset.zero;
        if (!taken) at = Offset.zero;
      } else {
        moving = true;
      }
      offsets[i] = at;
      _speeds[i] = v;
    }
    return moving;
  }

  // The viewer's studio has its parts out, whatever the film was showing when it was taken.
  FilmFrame get _bench => filmAt(chapters[3].still, wide: _wide);

  Pose _pose(FilmFrame f, int i) =>
      Pose.lerp(f.pieces[i], _bench.pieces[i], _free.value.clamp(0.0, 1.0));

  static double _turn(double from, double to, double t) =>
      from + ((to - from + 540) % 360 - 180) * t;

  // Puts the film, as the viewer has changed it, into [shown] and hands it on.
  void _refresh([double dt = 0]) {
    final Stage stage = shown.stage;
    final FilmFrame f = filmAt(time, wide: _wide);
    final double k = _free.value.clamp(0.0, 1.0);
    final StudioSet chosen = chosenSet.value;
    double mix(double a, double b) => a + (b - a) * k;
    if (!taken && k < 0.01) {
      final StudioSet now = f.day > 0.5
          ? StudioSet.gallery
          : f.neon[0] > 0.5
          ? StudioSet.neon
          : StudioSet.noir;
      if (chosenSet.value != now) chosenSet.value = now;
    }
    final Offset lean = _calm
        ? Offset.zero
        : Offset(_leanX.value, _leanY.value);
    final double day = mix(f.day, _day.value);
    final double iris = mix(f.iris, rig.iris);
    final double exposure = exposureOf(iris);
    final double fill = mix(f.fill, _fill.value);
    // The film plays its sequence on the small player too.
    final double sequence = taken ? rig.sequence : f.sequence;
    final double moved = taken ? 1 : 0;
    shown
      ..iris = iris
      ..kelvin = mix(f.kelvin, rig.kelvin)
      ..fill = fill
      ..sequence = sequence
      ..time = time
      ..day = day.clamp(0.0, 1.0)
      ..neon = <double>[
        for (final double n in f.neon)
          mix(n, _neon.value) * (0.55 + 0.45 * exposure),
      ]
      ..art = mix(
        f.art,
        math.max(f.art, switch (chosen) {
          StudioSet.noir => 0.45,
          StudioSet.gallery => 0.75,
          StudioSet.neon => 0.25,
        }),
      )
      ..focus = mix(
        math.max(0, f.focus + (restingIris - f.iris) * -18),
        focusOf(rig.iris),
      )
      ..softX = mix(f.softX, -188 + sequenceSlide(rig.sequence))
      ..soft = mix(f.soft, chosen == StudioSet.noir ? 0.4 : 0) * exposure
      ..floor = f.floor
      ..strips = f.strips * (1 - k)
      ..ripple = f.ripple * (1 - k)
      ..rippleAge = f.rippleAge
      ..edge = mix(f.edge, 1)
      ..zoom = mix(f.zoom, 1)
      ..pan = f.pan * (1 - k)
      ..letterbox = f.letterbox * (1 - k)
      ..lean = lean
      ..spacing = mix(f.spacing, _bench.spacing) * stage.unit
      ..lampAngle = <double>[
        for (int i = 0; i < 3; i++)
          _turn(
                f.lampAngle[i] + sequenceTurn(i, f.sequence) * (1 - moved),
                lamps[i] + _turned(i),
                k,
              ) +
              lean.dx * (26 - i * 6) +
              lean.dy * 8,
      ]
      ..lampPower = <double>[
        for (int i = 0; i < 3; i++)
          mix(
                f.lampPower[i],
                math.max(f.lampPower[i], const <double>[1, 0.7, 0.9][i]),
              ) *
              exposure *
              switch (i) {
                0 => mix(1, sequenceDim(rig.sequence)),
                1 => fill,
                _ => 1,
              },
      ];
    shown.rail = mix(
      (shown.lampPower.reduce((double a, double b) => a + b) / 1.5).clamp(
            0.0,
            1.0,
          ) *
          0.8,
      1,
    );
    shown.shapes = <Shape>[
      for (int i = 0; i < pieceCount; i++) _shape(_pose(f, i), i, stage, lean),
    ];

    _light.angleDegrees = shown.lampAngle[0];
    _light.step(_calm || dt == 0 ? 10 : dt);

    final Color ink = shown.day > 0.5
        ? const Color(0xFF0B0B0D)
        : const Color(0xFFF6F6F8);
    double carried = 0;
    for (int i = 0; i < pieceCount; i++) {
      // One thing fades out, then the other in.
      final FilmFrame bench = _bench;
      final bool same = f.parts[i] == bench.parts[i], mine = k >= 0.5;
      final double strength = same
          ? mix(f.content[i], bench.content[i])
          : mine
          ? bench.content[i] * (2 * k - 1)
          : f.content[i] * (1 - 2 * k);
      final double content = (strength * 50).round() / 50;
      carried = math.max(carried, content);
      final _PieceState p = _pieces[i];
      p.content.value = (mine ? bench.parts[i] : f.parts[i], content, ink);
      p.corners.value = _corners(_pose(f, i), shown.shapes[i], stage);
    }
    readout.value = (
      kelvin: (shown.kelvin / 50).round() * 50,
      iris: fNumber(shown.iris),
      fill: taken ? rig.fill : f.fill > 0.5,
      sequence: taken ? rig.playing : f.sequence > 0,
      mode: taken ? rig.mode : LampMode.orbit,
    );
    double tenth(double v) => (v * 10).round() / 10;
    final Offset origin = stage.toScreen(shown.pan * shown.zoom);
    _neonLight.value = (
      cyan: tenth(shown.neon[0]),
      pink: tenth(shown.neon[1]),
      amber: tenth(shown.neon[2]),
      origin: Offset(origin.dx.roundToDouble(), origin.dy.roundToDouble()),
      scale: (stage.unit * shown.zoom * 100).round() / 100,
      wide: stage.wide,
    );
    final double lit = (shown.edge * 20).roundToDouble();
    _glass.value = (
      shown.spacing.round(),
      lit.round(),
      (shown.day * 20).round(),
      (carried * 10).round(),
      (shown.neon[1].clamp(0.0, 1.0) * 10).round(),
    );
    _caption.value = (
      f.chapter,
      taken ? 1 : (f.caption * 25).round() / 25,
      shown.day > 0.5,
      taken,
    );
    _barShown.value = (_bar.value.clamp(0.0, 1.0) * 20).round() / 20;
    _frame.value++;
  }

  // The radius in small steps, and whole rounds as one, so that it asks for few builds.
  (double, double) _corners(Pose pose, Shape shape, Stage stage) {
    final double half = shape.rect.shortestSide / 2;
    if (shape.radius >= half - 1) return (999, 2);
    return ((shape.radius / 2).round() * 2, (pose.n * 4).round() / 4);
  }

  Shape _shape(Pose p, int i, Stage stage, Offset lean) {
    final double zoom = shown.zoom;
    final Offset at =
        stage.toScreen((Offset(p.x, p.y) + shown.pan) * zoom) +
        offsets[i] +
        lean * (6 * stage.unit);
    final Rect rect = Rect.fromCenter(
      center: at,
      width: p.w * zoom * stage.unit,
      height: p.h * zoom * stage.unit,
    );
    return Shape(rect, p.radius * zoom * stage.unit, p.n);
  }

  // The viewer's hand.

  @override
  void claim(int pointer) => _claimed.add(pointer);

  @override
  void set(void Function(Rig rig) change) {
    take();
    change(rig);
    _fill.target = rig.fill ? 1 : 0;
    _wakeControls();
    _calm ? _refresh() : _run();
  }

  @override
  void chooseMode(LampMode mode) {
    set((Rig r) {
      // The lamps start from where they are.
      for (int i = 0; i < 3; i++) {
        lamps[i] += r.turn;
      }
      r
        ..mode = mode
        ..phase = 0;
    });
  }

  /// The film stops, and the studio is the viewer's: as it is, with all its lamps.
  void take() {
    if (taken) return;
    playing.value = false;
    final FilmFrame f = filmAt(time, wide: _wide);
    rig
      ..iris = f.iris
      ..kelvin = f.kelvin
      ..fill = f.fill > 0.5
      ..playing = false
      ..sequence = f.sequence
      ..mode = LampMode.still
      ..phase = 0;
    _fill
      ..snap(f.fill)
      ..target = rig.fill ? 1 : 0;
    for (int i = 0; i < 3; i++) {
      // Where they stand now, less what the sequence adds.
      lamps[i] = f.lampAngle[i];
    }
    _day
      ..snap(shown.day)
      ..target = chosenSet.value.day;
    _neon
      ..snap(shown.neon[0])
      ..target = chosenSet.value.tubes;
    _free.target = 1;
    _run();
  }

  /// A change of set is a change of light.
  void choose(StudioSet to) {
    take();
    chosenSet.value = to;
    _day.target = to.day;
    _neon.target = to.tubes;
    _wakeControls();
  }

  void toggle() {
    if (_calm) return;
    if (playing.value) {
      playing.value = false;
    } else {
      _free.target = 0;
      playing.value = true;
    }
    _wakeControls();
  }

  /// Goes to the second [to] of the film.
  void seek(double to) {
    time = to % filmLength;
    if (taken) _free.snap(0);
    _wakeControls();
    _calm ? _refresh() : _run();
  }

  /// To the chapter [by] before or after: its start, or standing still its best second.
  void step(int by) {
    final int to = (chapterAt(time) + by) % chapters.length;
    seek(
      _calm || !playing.value ? chapters[to].still : chapters[to].start + 0.01,
    );
  }

  void _wakeControls() {
    _idle = 0;
    _bar.target = 1;
    _run();
  }

  void _point(Offset at) {
    _pointed = at;
    if (_calm) return;
    final Size size = shown.stage.size;
    _leanX.target = (at.dx / size.width * 2 - 1).clamp(-1.0, 1.0);
    _leanY.target = (at.dy / size.height * 2 - 1).clamp(-1.0, 1.0);
  }

  void _down(PointerDownEvent e) {
    // A control keeps the focus that it has just asked for.
    if (!_claimed.contains(e.pointer)) _node.requestFocus();
    if (_looking) setState(() => _looking = false);
    take();
    _wakeControls();
    final Offset p = e.localPosition;
    _lamp = null;
    _held = null;
    // A control on a piece has this pointer: the piece stays.
    if (_claimed.contains(e.pointer)) return;
    for (int i = 0; i < 3; i++) {
      if ((shown.lampAt(i) - p).distance < 32) _lamp = i;
    }
    if (_lamp != null) return;
    // The smallest piece under the finger that can be seen.
    double best = double.infinity;
    for (int i = 0; i < pieceCount; i++) {
      final Rect r = shown.shapes[i].rect;
      if (r.inflate(4).contains(p) && r.width * r.height < best) {
        if (_buried(i)) continue;
        best = r.width * r.height;
        _held = i;
      }
    }
    if (_held case final int i) _speeds[i] = Offset.zero;
  }

  // Whether piece [i] waits inside another.
  bool _buried(int i) {
    final Rect r = shown.shapes[i].rect;
    for (int j = 0; j < pieceCount; j++) {
      if (j == i) continue;
      final Rect o = shown.shapes[j].rect.inflate(1);
      if (o.width * o.height > r.width * r.height &&
          o.contains(r.topLeft) &&
          o.contains(r.bottomRight)) {
        return true;
      }
    }
    return false;
  }

  void _move(PointerMoveEvent e) {
    _wakeControls();
    // Turning a knob does not tip the light.
    if (_claimed.contains(e.pointer)) {
      _pointed = e.localPosition;
      return;
    }
    _point(e.localPosition);
    if (_lamp case final int i) {
      final Stage stage = shown.stage;
      // Where the lean turns it, taken off again.
      lamps[i] =
          stage.angleOf(stage.toDesign(e.localPosition)) -
          shown.lean.dx * (26 - i * 6) -
          shown.lean.dy * 8 -
          _turned(i);
    } else if (_held case final int i) {
      // With what waits inside it.
      for (int j = 0; j < pieceCount; j++) {
        if (j != i &&
            _buried(j) &&
            shown.shapes[i].rect.contains(shown.shapes[j].rect.center)) {
          offsets[j] += e.delta;
        }
      }
      offsets[i] += e.delta;
      _speeds[i] = e.delta * 60;
    }
    _calm ? _refresh() : _run();
  }

  void _up([PointerEvent? e]) {
    _claimed.remove(e?.pointer);
    if (_held case final int i) {
      if (_calm) _speeds[i] = Offset.zero;
      // The ones inside fly with it.
      for (int j = 0; j < pieceCount; j++) {
        if (j != i && _buried(j)) _speeds[j] = _speeds[i];
      }
    }
    _held = _lamp = null;
    _run();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.space) {
      // On a focused button the space bar presses it.
      if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
      toggle();
    } else if (key == LogicalKeyboardKey.arrowRight) {
      step(1);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      step(-1);
    } else if (key == LogicalKeyboardKey.digit1) {
      choose(StudioSet.noir);
    } else if (key == LogicalKeyboardKey.digit2) {
      choose(StudioSet.gallery);
    } else if (key == LogicalKeyboardKey.digit3) {
      choose(StudioSet.neon);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _fit(Size size, EdgeInsets safe, bool calm) {
    if (size == shown.stage.size &&
        calm == _calm &&
        safe.top == _top &&
        safe.bottom == _bottom &&
        shown.shapes.isNotEmpty) {
      return;
    }
    if (calm && (!_calm || shown.shapes.isEmpty)) {
      time = chapters[chapterAt(time)].still;
      playing.value = false;
      _ticker.stop();
    }
    _calm = calm;
    _top = safe.top;
    _bottom = safe.bottom;
    shown.stage = Stage(size);
    _wide = shown.stage.wide;
    // Building reads the notifiers, so their first values come after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refresh();
      if (!_calm) _run();
    });
    if (shown.shapes.isEmpty) {
      shown.shapes = List<Shape>.filled(
        pieceCount,
        Shape(shown.stage.middle & const Size(1, 1), 0, 2),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AppSurface(
    brightness: Brightness.dark,
    child: Focus(
      focusNode: _node,
      autofocus: true,
      onKeyEvent: _key,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) {
          final EdgeInsets safe = MediaQuery.paddingOf(context);
          _fit(room.biggest, safe, MediaQuery.disableAnimationsOf(context));
          final VoidCallback? back = AppHost.backOf(context);
          final AppLook? look = AppLook.of(context);
          return ClipRect(
            child: MouseRegion(
              onHover: (PointerHoverEvent e) {
                _wakeControls();
                _point(e.localPosition);
              },
              onExit: (_) {
                _leanX.target = 0;
                _leanY.target = 0;
              },
              child: GlassGlowScope(
                child: GlassLayerGroup(
                  light: _light,
                  shareBackdrop: false,
                  child: GlassScene(
                    background: RepaintBoundary(
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: SetPainter(shown, _frame),
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        ValueListenableBuilder<NeonState>(
                          valueListenable: _neonLight,
                          builder: (BuildContext context, NeonState now, _) =>
                              NeonLight(now),
                        ),
                        _stage(context),
                        IgnorePointer(
                          child: CustomPaint(
                            painter: EdgeLightPainter(shown, _frame),
                          ),
                        ),
                        IgnorePointer(
                          child: CustomPaint(
                            painter: LampPainter(shown, _frame),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: math.max(16, safe.bottom) + 62,
                          child: IgnorePointer(child: _captionLine()),
                        ),
                        if (back != null)
                          Positioned(
                            top: safe.top + 10,
                            left: 12,
                            child: const BackGlass(),
                          ),
                        if (_looking)
                          if (look?.picker case final WidgetBuilder picker)
                            Positioned(
                              left: 12,
                              right: 12,
                              bottom: math.max(16, safe.bottom) + 60,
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
                          left: 12,
                          right: 12,
                          bottom: math.max(12, safe.bottom),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 560),
                              // Between its buttons a touch is not one on the stage.
                              child: Listener(
                                behavior: HitTestBehavior.deferToChild,
                                onPointerDown: (_) => _wakeControls(),
                                child: _controls(context),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _stage(BuildContext context) {
    final Widget water = CustomMultiChildLayout(
      delegate: _Places(this),
      children: <Widget>[
        for (int i = 0; i < pieceCount; i++)
          LayoutId(id: i, key: ValueKey<int>(i), child: _Piece(this, i)),
      ],
    );
    return Semantics(
      container: true,
      label: 'Studio stage: drag the lamps or the glass',
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerMove: _move,
        onPointerUp: _up,
        onPointerCancel: _up,
        // A drag on the stage does not scroll the page around it.
        child: GestureDetector(
          excludeFromSemantics: true,
          onPanStart: (_) {},
          child: ValueListenableBuilder<(int, int, int, int, int)>(
            valueListenable: _glass,
            child: water,
            builder:
                (
                  BuildContext context,
                  (int, int, int, int, int) now,
                  Widget? child,
                ) {
                  final (int spacing, int lit, int day, int carried, int neon) =
                      now;
                  final AppLook? look = AppLook.of(context);
                  final GlassOpticalSpec base =
                      look?.spec ?? studioGlass(AppleTheme.of(context).glass);
                  final double d = day / 20, l = lit / 20;
                  // Dark enough behind white words, milky in the white room.
                  // And darker still before the neon, which shines through.
                  final double night =
                      -0.04 - (0.22 + 0.14 * neon / 10) * carried / 10;
                  return GlassMerge(
                    spacing: spacing.toDouble(),
                    thickness: 140 * shown.stage.unit,
                    tint: look?.tint,
                    spec: base.copyWith(
                      tint: night + (0.56 - night) * d,
                      rimStrength: base.rimStrength * l * (1 + 0.25 * d),
                      gloss: base.gloss * l,
                      shadowOpacity: base.shadowOpacity * (1 - 0.6 * d),
                      innerDark: base.innerDark * (1 - d),
                    ),
                    child: child!,
                  );
                },
          ),
        ),
      ),
    );
  }

  Widget _captionLine() => ValueListenableBuilder<(int, double, bool, bool)>(
    valueListenable: _caption,
    builder: (BuildContext context, (int, double, bool, bool) now, _) {
      final (int i, double opacity, bool light, bool mine) = now;
      final Color ink = light
          ? const Color(0xFF0B0B0D)
          : const Color(0xFFF4F4F6);
      final String line = mine
          ? 'Drag a lamp. Throw the glass.'
          : chapters[i].caption;
      final String name = mine
          ? 'YOUR STUDIO'
          : '0${i + 1}  ${chapters[i].name.toUpperCase()}';
      final bool large = shown.stage.size.width >= 700;
      return Semantics(
        liveRegion: true,
        container: true,
        label: line,
        child: ExcludeSemantics(
          child: Opacity(
            opacity: opacity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: type(
                    10,
                    weight: 600,
                    color: ink.withValues(alpha: 0.55),
                    spacing: 2.6,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    line,
                    maxLines: 1,
                    style: type(
                      large ? 30 : 21,
                      weight: 300,
                      color: ink,
                      height: 1.25,
                      spacing: large ? -0.6 : -0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _controls(BuildContext context) {
    final AppLook? look = AppLook.of(context);
    final Widget row = Row(
      children: <Widget>[
        if (_calm) ...<Widget>[
          barButton(
            Icons.chevron_left_rounded,
            'Previous chapter',
            () => step(-1),
          ),
          barButton(Icons.chevron_right_rounded, 'Next chapter', () => step(1)),
        ] else
          ValueListenableBuilder<bool>(
            valueListenable: playing,
            builder: (BuildContext context, bool on, _) => barButton(
              on ? Icons.pause_rounded : Icons.play_arrow_rounded,
              on ? 'Pause' : 'Play',
              toggle,
            ),
          ),
        const SizedBox(width: 4),
        Expanded(
          child: Scrubber(
            time: _frame,
            position: () => time,
            onStart: () {
              _scrubbing = true;
              _wasPlaying = playing.value;
            },
            onSeek: seek,
            onEnd: () {
              _scrubbing = false;
              playing.value = _wasPlaying;
              _run();
            },
            onStep: step,
          ),
        ),
        const SizedBox(width: 6),
        ValueListenableBuilder<StudioSet>(
          valueListenable: chosenSet,
          builder: (BuildContext context, StudioSet chosen, _) =>
              SetSwitch(chosen: chosen, onChosen: choose),
        ),
        if (tiltNeedsAsk && !_tiltAsked && !_calm)
          barButton(
            Icons.screen_rotation_rounded,
            'Tilt to move the light',
            () {
              askTilt().then((bool yes) {
                if (!yes || !mounted) return;
                _listen();
                setState(() => _tiltAsked = true);
              });
            },
          ),
        if (look?.picker != null)
          barButton(Icons.palette_outlined, 'Change the look', () {
            setState(() => _looking = !_looking);
            _wakeControls();
          }),
      ],
    );
    return ValueListenableBuilder<double>(
      valueListenable: _barShown,
      child: row,
      builder: (BuildContext context, double shown, Widget? child) =>
          // Gone, a touch goes to the stage; the keys and a reader still have it.
          IgnorePointer(
            ignoring: shown < 0.5,
            child: GlassSurface(
              borderRadius: Round.pill,
              presence: shown,
              tint: const Color(0xB30A0A0C),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: MetaData(
                behavior: HitTestBehavior.opaque,
                child: Opacity(
                  opacity: shown,
                  alwaysIncludeSemantics: true,
                  child: child,
                ),
              ),
            ),
          ),
    );
  }
}

// What of a piece asks for a new build: what it is, not where it is.
class _PieceState {
  final ValueNotifier<(double, double)> corners =
      ValueNotifier<(double, double)>((999, 2));
  final ValueNotifier<(Part, double, Color)> content =
      ValueNotifier<(Part, double, Color)>((
        Part.none,
        0,
        const Color(0xFFFFFFFF),
      ));

  void dispose() {
    corners.dispose();
    content.dispose();
  }
}

class _Places extends MultiChildLayoutDelegate {
  _Places(this.app) : super(relayout: app._frame);

  final StudioAppState app;

  @override
  void performLayout(Size size) {
    for (int i = 0; i < pieceCount; i++) {
      final Rect r = app.shown.shapes[i].rect;
      layoutChild(i, BoxConstraints.tight(r.size));
      positionChild(i, r.topLeft);
    }
  }

  @override
  bool shouldRelayout(_Places old) => old.app != app;
}

class _Piece extends StatelessWidget {
  const _Piece(this.app, this.index);

  final StudioAppState app;
  final int index;

  @override
  Widget build(BuildContext context) {
    final _PieceState state = app._pieces[index];
    final Widget content = ValueListenableBuilder<(Part, double, Color)>(
      valueListenable: state.content,
      builder: (BuildContext context, (Part, double, Color) now, _) {
        final (Part part, double opacity, Color ink) = now;
        if (opacity <= 0 || part == Part.none) {
          return const SizedBox.expand();
        }
        final bool wide = app._wide;
        // Its controls are there once it can be seen.
        final bool there = opacity > 0.6;
        return IgnorePointer(
          ignoring: !there,
          child: ExcludeFocus(
            excluding: !there,
            child: ExcludeSemantics(
              excluding: !there,
              child: Opacity(
                opacity: opacity,
                child: FittedBox(
                  child: SizedBox.fromSize(
                    size: partSize(part, wide: wide),
                    child: KeyedSubtree(
                      key: ValueKey<Part>(part),
                      child: partContent(part, ink, app, wide: wide),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    return ValueListenableBuilder<(double, double)>(
      valueListenable: state.corners,
      child: content,
      builder:
          (
            BuildContext context,
            (double, double) corners,
            Widget? child,
          ) => GlassSurface(
            glassId: index,
            // It is where the film says, without a spring of the merge behind it.
            glassTransition: GlassTransition.identity,
            borderRadius: corners.$1,
            cornerExponent: corners.$2,
            clipBehavior: Clip.none,
            child: child!,
          ),
    );
  }
}
