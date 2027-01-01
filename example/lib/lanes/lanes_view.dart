/// The moving lanes on screen, and what `site/main.ts` does to drive them.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'lane_field.dart';
import 'scenes.dart';
import 'spring.dart';
import 'strips.dart';

export 'scenes.dart' show SceneId;

/// A title of the menu as it is drawn in this frame.
@immutable
class MenuTitle {
  const MenuTitle({
    required this.index,
    required this.label,
    required this.center,
    required this.size,
    required this.angle,
  });
  final int index;
  final String label;
  final Offset center;

  /// Length of the word and height of its lane, before it is turned by [angle].
  final Size size;
  final double angle;
}

/// The fonts of the site that come with this app.
const Map<String, (String, double, double)> _faces = {
  'geist': ('Geist', 100, 900),
  'google': ('GoogleSans', 100, 900),
  'snpro': ('SNPro', 200, 900),
  'shoulders': ('BigShoulders', 100, 900),
  'monawide': ('MonaSansWide', 200, 900),
  'mona': ('MonaSans', 200, 900),
};

/// What the "Dynamic" choice of a motion picks from.
const Map<String, List<String>> _ways = {
  'turn': ['flip', 'spin', 'roll'],
  'turnFrom': ['near', 'top', 'bottom', 'random'],
  'flow': ['mixed', 'left', 'right'],
};

class _Signal extends ChangeNotifier {
  void send() => notifyListeners();
}

/// Drives the lanes. Listeners hear of changes of place and of state; to follow
/// the movement frame by frame, listen to [frames].
class LanesController extends ChangeNotifier {
  LanesController({required Map<String, dynamic> content})
    : _scenes = buildScenes(content),
      _field = LaneField(StripCache()) {
    final look = content['look'];
    _look = look is Map ? look.cast<String, dynamic>() : const {};
  }

  final Scenes _scenes;
  final LaneField _field;
  late final Map<String, dynamic> _look;

  /// Notifies once per frame, after the lanes have moved.
  Listenable get frames => _frames;
  final _Signal _frames = _Signal();

  /// Called with the time each paint of the lanes took.
  void Function(Duration)? onPaintTime;

  /// Height at the top that belongs to the buttons, below the safe area. The
  /// menu keeps clear of it.
  double head = 83;

  SceneId _scene = SceneId.home;
  SceneId _below = SceneId.home;
  SceneId _under = SceneId.home;
  SceneId get scene => _scene;

  /// The maths behind the lanes.
  LaneField get field => _field;

  /// Height of a big row in px, as the glass wants it for `lane`.
  double get laneHeight => _ready ? _field.big : 0;

  bool _calm = false;

  /// Reduced motion: no drift, turns become fades.
  bool get calm => _calm;
  set calm(bool value) {
    if (_calm == value) return;
    _calm = value;
    _field.calm = value;
    if (value) _k.target = 0;
    if (_ready) _field.resize(_size.width, _size.height, _head);
    notifyListeners();
  }

  bool _ready = false;
  Size _size = Size.zero;
  double _dpr = 1, _head = 0;
  int _intro = 0;
  List<StripWish> _warm = [];
  double _sinceStart = 0;
  bool _warmed = false;

  // The pointer, and the soft point that swims after it.
  final Spring _x = Spring(0, 3.2, 0.8);
  final Spring _y = Spring(0, 3.2, 0.8);
  final Spring _k = Spring(0, 1.6, 1);
  double _turned = 0;
  Offset? _onRows;

  /// Whether the mouse is on something on the lanes that can be opened.
  final ValueNotifier<bool> _hand = ValueNotifier(false);

  Rgb get _paper {
    final chosen = _look['simplePaper'] ?? 'auto';
    final dark = chosen == 'auto'
        ? ui.PlatformDispatcher.instance.platformBrightness ==
              ui.Brightness.dark
        : chosen == 'dark';
    return dark ? const Rgb(11 / 255, 11 / 255, 12 / 255) : const Rgb.grey(1);
  }

  LaneScene _rowsOf(SceneId id) => id == SceneId.simple
      ? blankScene(_scenes.of(_below), _paper)
      : _scenes.of(id);

  static int _laneOf(SceneId id) {
    final i = sections.indexOf(id);
    return i < 0 ? 0 : menuLanes[i];
  }

  /// Opens a place. [cut] changes it at once, [from] is the lane the turn
  /// begins at; 0 takes the lane of the place.
  void show(SceneId next, {bool cut = false, int from = 0}) {
    final prev = _scene;
    if (next == prev && !cut) return;
    final what = cut
        ? Change.cut
        : next == SceneId.menu || (prev == SceneId.menu && next == _under)
        ? Change.menu
        : Change.place;
    if (next == SceneId.menu && prev != SceneId.menu) _under = prev;
    _scene = next;
    if (next != SceneId.simple) {
      _below = next;
    } else if (prev != SceneId.simple) {
      _below = prev;
    }
    _intro = 0;
    if (_ready) {
      // The menu always grows out of the lanes in the same way.
      if (what == Change.place) _moveLanes();
      final paged = next == SceneId.simple || prev == SceneId.simple;
      _field.show(
        _rowsOf(next),
        what,
        from: from != 0 ? from : _laneOf(sections.contains(next) ? next : prev),
        again: paged,
        haste: next == SceneId.simple ? 1.6 : 1,
        behind: paged ? _paper : behindRows,
      );
      if (cut) _field.update(0);
    }
    _hand.value = false;
    notifyListeners();
  }

  /// The menu row under the pointer or with focus, 0..4.
  void point(int? menuIndex) {
    if (menuIndex != null && _scene != SceneId.menu) return;
    final lane = menuIndex == null ? null : menuLanes[menuIndex];
    if (_field.active == lane) return;
    _field.point(lane);
    notifyListeners();
  }

  /// The menu row whose lane is under a point.
  int? menuIndexAt(Offset position) {
    final lane = _field.laneAt(position.dx, position.dy);
    return lane == null ? null : menuLanes.indexOf(lane);
  }

  /// The wheel on the home scene.
  void boost(double pixels) {
    if (_scene != SceneId.home || _calm) return;
    final push = lookNum(_look, 'wheel', 100) / 100;
    _field.boost.value = clampD(
      _field.boost.value + pixels * 0.012 * push,
      -14 * push,
      14 * push,
    );
  }

  /// This frame's menu titles, for hit areas and semantics.
  List<MenuTitle> get menuTitles {
    if (_scene != SceneId.menu || !_ready) return const [];
    final c = math.cos(_field.angle);
    final s = math.sin(_field.angle);
    return [
      for (var i = 0; i < menuLanes.length; i++)
        () {
          final lane = _field.lane(menuLanes[i]);
          final u = (lane.b ?? lane.a).anchor;
          return MenuTitle(
            index: i,
            label: _scenes.menu.text(menuLanes[i]).first.text,
            center: Offset(
              _size.width / 2 + u * c - lane.v * s,
              _size.height / 2 + u * s + lane.v * c,
            ),
            size: Size(_field.titleHalf(menuLanes[i]) * 2 * lane.h, lane.h),
            angle: _field.angle,
          );
        }(),
    ];
  }

  /// Where the phrase under this point leads.
  String? linkAt(Offset position) {
    if (_scene == SceneId.simple || !_ready) return null;
    final hit = _field.textAt(position.dx, position.dy);
    return hit == null ? null : _scenes.links[hit.text];
  }

  double brightnessAt(Offset position, double reach) =>
      _field.brightness(position.dx, position.dy, reach);

  // ------------------------------------------------------------ the look

  String _choice(String key, String fallback) {
    final v = _look[key];
    if (v == 'dynamic') {
      final ways = _ways[key]!;
      return ways[math.Random().nextInt(ways.length)];
    }
    return v is String ? v : fallback;
  }

  /// How the lanes turn and run from now on.
  void _moveLanes() {
    final turn = _choice('turn', 'flip');
    final from = _choice('turnFrom', 'near');
    final flow = _choice('flow', 'mixed');
    _field.moves = LaneMoves(
      turn: Turn.values.asNameMap()[turn] ?? Turn.flip,
      from: TurnFrom.values.asNameMap()[from] ?? TurnFrom.near,
      flow: RowFlow.values.asNameMap()[flow] ?? RowFlow.mixed,
    );
  }

  Letters _letters(String font, String weight, double w, double size) {
    final (family, thin, thick) = _faces[_look[font]] ?? _faces['geist']!;
    return Letters(
      family,
      clampD(lookNum(_look, weight, w), thin, thick),
      size / 100,
    );
  }

  LaneStyle _style() {
    double n(String key, double fallback) => lookNum(_look, key, fallback);
    return LaneStyle(
      bold: _letters('font', 'rowWeight', 800, n('letters', 100)),
      little: _letters('smallFont', 'weight', 480, n('smallLetters', 100)),
      title: _letters('menuFont', 'menuWeight', 800, 100),
      gap: n('gap', 100) / 100,
      rows: n('rows', 10),
      small: n('small', 25) / 100,
      grow: n('grow', 145) / 100,
      growPace: n('growSpeed', 100) / 100,
      growSwing: n('growBounce', 22) / 100,
      growDim: n('growDim', 0) / 100,
      menuHeight: n('menuHeight', 100) / 100,
      menuOuterHeight: n('menuOuterHeight', 50) / 100,
      icon: n('rowIconSize', 94) / 100,
      punch: n('rowIcons', 100) / 100,
      pace: n('turnSpeed', 100) / 100,
      step: n('turnStep', 34) / 1000,
      breathe: n('breathe', 0) / 100,
      away: n('away', 0),
    );
  }

  /// The view has this size now.
  void _layout(Size size, double dpr, double top) {
    final headNow = top + head;
    if (size.isEmpty || (size == _size && dpr == _dpr && headNow == _head)) {
      return;
    }
    final resized = size != _size || dpr != _dpr;
    _size = size;
    _dpr = dpr;
    _head = headNow;
    final phone = size.shortestSide < 820;
    _field.strips
      ..budget = (phone ? 64 : 180) << 20
      ..maxWidth = phone ? 4096 : 8192;
    _field
      ..base = lookNum(_look, 'angle', -45) * math.pi / 180
      ..speed = lookNum(_look, 'speed', 1)
      ..calm = _calm
      ..scale = math.min(
        math.min(dpr, 2),
        math.sqrt(9e6 / (size.width * size.height)),
      );
    _field.resize(size.width, size.height, headNow, _style());
    if (!_ready) {
      _ready = true;
      _moveLanes();
      final rows = _rowsOf(_scene);
      // The lanes start empty, and turn after the first two pictures.
      _field.show(_calm ? rows : emptyScene(rows), Change.cut);
      _intro = _calm ? 0 : 3;
    }
    _field.update(0);
    if (resized && _warmed) {
      _warmed = false;
      _sinceStart = 0;
    }
  }

  void _advance(double dt) {
    if (!_ready) return;
    if (_intro > 0 && --_intro == 0) {
      _field.show(
        _rowsOf(_scene),
        Change.place,
        from: _laneOf(_scene),
        again: true,
      );
    }
    _field.lean.target =
        _turned * 2 * lookNum(_look, 'lean', 0) * math.pi / 180;
    _field
      ..nearX = _x.value
      ..nearY = _y.value
      ..nearK = _k.value;
    _holdRow();
    _field.update(dt);
    _x.step(dt);
    _y.step(dt);
    _k.step(dt);
    // Texts of the next scenes are drawn ahead, one per quiet frame.
    _sinceStart += dt;
    if (!_warmed && _sinceStart > 0.7) {
      _warmed = true;
      _warm = [
        for (final id in [SceneId.menu, ...sections])
          ..._field.wishes(_scenes.of(id)),
      ];
    }
    if (_warm.isNotEmpty && !_field.busy) {
      final wish = _warm.removeLast();
      if (!_field.strips.has(wish)) _field.strips.get(wish);
    }
    _frames.send();
  }

  /// A lane waits while the mouse is on a text that leads somewhere, also when
  /// the text comes to the mouse.
  void _holdRow() {
    final at = _onRows;
    final hit = at != null && _scene != SceneId.simple
        ? _field.textAt(at.dx, at.dy)
        : null;
    final leads = hit != null && _scenes.links.containsKey(hit.text);
    _field.held = leads ? hit.lane : null;
    _hand.value = leads || (at != null && _field.laneAt(at.dx, at.dy) != null);
  }

  void _track(Offset at, PointerDeviceKind kind) {
    if (_k.value < 0.02) {
      _x.snap(at.dx);
      _y.snap(at.dy);
    } else {
      _x.target = at.dx;
      _y.target = at.dy;
    }
    _k.target = _calm ? 0 : 1;
    if (kind == PointerDeviceKind.mouse && _size.width > 0) {
      _turned = at.dx / _size.width - 0.5;
    }
  }

  /// The device leans to one side: the rows lean with it, as with the pointer.
  /// `turned` of the site, -0.7 to 0.7.
  void tilt(double turned) => _turned = turned;

  /// The pointer is gone.
  void _letGo() {
    _k.target = 0;
    _onRows = null;
  }

  @override
  void dispose() {
    _field.strips.dispose();
    _frames.dispose();
    _hand.dispose();
    super.dispose();
  }
}

/// The lanes. It follows the pointer wherever it is, also over widgets above it,
/// and blocks none of them.
class LanesView extends StatefulWidget {
  const LanesView({super.key, required this.controller});
  final LanesController controller;

  @override
  State<LanesView> createState() => _LanesViewState();
}

class _LanesViewState extends State<LanesView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  /// The event that reached the lanes themselves, so nothing lay above them.
  int _direct = -1;

  LanesController get _lanes => widget.controller;

  @override
  void initState() {
    super.initState();
    _ticker.start();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_anywhere);
  }

  @override
  void didUpdateWidget(LanesView old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) old.controller._letGo();
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_anywhere);
    _ticker.dispose();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    final seconds = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _lanes._advance(clampD(seconds, 0.0001, 1 / 24));
  }

  void _anywhere(PointerEvent e) {
    if (e is PointerRemovedEvent ||
        ((e is PointerUpEvent || e is PointerCancelEvent) &&
            e.kind != PointerDeviceKind.mouse)) {
      _lanes._letGo();
      return;
    }
    if (e is! PointerHoverEvent &&
        e is! PointerDownEvent &&
        e is! PointerMoveEvent) {
      return;
    }
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    _lanes._track(box.globalToLocal(e.position), e.kind);
    if (e.timeStamp.inMicroseconds != _direct) _lanes._onRows = null;
  }

  /// A pointer on the lanes, not on anything above them.
  void _onLanes(PointerEvent e) {
    _direct = e.timeStamp.inMicroseconds;
    final mouse = e.kind == PointerDeviceKind.mouse;
    _lanes._onRows = mouse ? e.localPosition : null;
    // On touch a finger may slide over the menu lanes.
    if (_lanes.scene == SceneId.menu && (mouse || e.down)) {
      _lanes.point(_lanes.menuIndexAt(e.localPosition));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    final top = MediaQuery.maybePaddingOf(context)?.top ?? 0;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _lanes._calm = true;
      _lanes._field.calm = true;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        _lanes._layout(constraints.biggest, dpr, top);
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerHover: _onLanes,
          onPointerDown: _onLanes,
          onPointerMove: _onLanes,
          child: ValueListenableBuilder<bool>(
            valueListenable: _lanes._hand,
            builder: (context, hand, child) => MouseRegion(
              cursor: hand ? SystemMouseCursors.click : MouseCursor.defer,
              child: child,
            ),
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size.infinite,
                painter: _LanesPainter(_lanes),
                isComplex: true,
                willChange: true,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// How strongly a turning lane comes towards you.
const double _depth = 0.24;

class _LanesPainter extends CustomPainter {
  _LanesPainter(this.lanes) : super(repaint: lanes._frames);
  final LanesController lanes;

  static final Paint _fill = Paint();
  static final Paint _text = Paint()..filterQuality = FilterQuality.low;
  static final Paint _icon = Paint()..filterQuality = FilterQuality.medium;
  static final Paint _layer = Paint();
  static final Float64List _tilt = Float64List(16)
    ..[0] = 1
    ..[10] = 1
    ..[15] = 1;
  static const Rect _iconSource = Rect.fromLTWH(
    0,
    0,
    iconSide + 0.0,
    iconSide + 0.0,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final timer = lanes.onPaintTime == null ? null : (Stopwatch()..start());
    final field = lanes._field;
    final back = field.backdrop;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    _fill.color = Color.fromARGB(
      255,
      (back.r * 255).round(),
      (back.g * 255).round(),
      (back.b * 255).round(),
    );
    canvas.drawRect(Offset.zero & size, _fill);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(field.angle);
    final c = math.cos(field.angle);
    final s = math.sin(field.angle);
    final reach =
        math.sqrt(size.width * size.width + size.height * size.height) * 0.65;
    // The lower edge runs a pixel under the next lane, so there is no seam.
    final bleed = 1.25 / lanes._dpr;
    for (final lane in field.lanes) {
      if (!lane.visible) continue;
      // The part of the lane that is on the screen.
      var from = -reach, to = reach;
      if (lane.angle == 0) {
        final half = lane.h / 2 + bleed;
        final w = size.width / 2, h = size.height / 2;
        if (c.abs() > 1e-3) {
          final a = (-w + lane.v * s) / c, b = (w + lane.v * s) / c;
          final more = (half * s / c).abs();
          from = math.max(from, math.min(a, b) - more);
          to = math.min(to, math.max(a, b) + more);
        }
        if (s.abs() > 1e-3) {
          final a = (-h - lane.v * c) / s, b = (h - lane.v * c) / s;
          final more = (half * c / s).abs();
          from = math.max(from, math.min(a, b) - more);
          to = math.min(to, math.max(a, b) + more);
        }
        if (from >= to) continue;
      }
      _row(canvas, field, lane, from, to, bleed);
    }
    canvas.restore();
    if (timer != null) lanes.onPaintTime!(timer.elapsed);
  }

  void _row(
    Canvas canvas,
    LaneField field,
    Lane lane,
    double from,
    double to,
    double bleed,
  ) {
    final h = lane.h;
    final top = lane.v - h / 2;
    final punch = field.style.punch;
    final b = lane.showB ? lane.b : null;

    if (b != null && lane.angle != 0) {
      // Past the first quarter turn the new face is on both sides, so a lane
      // can go round more than once.
      final cos = math.cos(lane.angle);
      final side = lane.angle > math.pi / 2 ? b : lane.a;
      _tilt[5] = cos;
      _tilt[7] = -math.sin(lane.angle) * _depth / h;
      canvas.save();
      canvas.translate(0, lane.v);
      canvas.transform(_tilt);
      canvas.translate(0, -lane.v);
      _fill.color = side.background(lane.shade);
      canvas.drawRect(Rect.fromLTRB(from, top, to, top + h + bleed), _fill);
      if (cos < 0) {
        // The back face is mirrored again, so its text reads as it should.
        canvas.translate(0, lane.v * 2);
        canvas.scale(1, -1);
      }
      _letters(canvas, side, top, h, from, to, punch, lane.shade);
      canvas.restore();
    } else if (b != null && lane.roll > 0 && lane.mode == Turn.roll) {
      // The incoming face pushes the old one up and out of the lane.
      canvas.save();
      canvas.clipRect(
        Rect.fromLTRB(from, top, to, top + h + bleed),
        doAntiAlias: true,
      );
      _face(canvas, lane.a, top - lane.roll * h, h, from, to, bleed, punch);
      _face(canvas, b, top + (1 - lane.roll) * h, h, from, to, bleed, punch);
      canvas.restore();
    } else {
      _face(canvas, lane.a, top, h, from, to, bleed, punch);
      if (b != null && lane.roll > 0) {
        _layer.color = Color.fromRGBO(0, 0, 0, clampD(lane.roll, 0, 1));
        canvas.saveLayer(Rect.fromLTRB(from, top, to, top + h + bleed), _layer);
        _face(canvas, b, top, h, from, to, bleed, punch);
        canvas.restore();
      }
    }
  }

  void _face(
    Canvas canvas,
    Side side,
    double top,
    double h,
    double from,
    double to,
    double bleed,
    double punch,
  ) {
    _fill.color = side.background(1);
    canvas.drawRect(Rect.fromLTRB(from, top, to, top + h + bleed), _fill);
    _letters(canvas, side, top, h, from, to, punch, 1);
  }

  void _letters(
    Canvas canvas,
    Side side,
    double top,
    double h,
    double from,
    double to,
    double punch,
    double shade,
  ) {
    final strip = side.strip;
    final image = strip?.image;
    if (strip == null || image == null) return;
    // Screen px per strip px, the length of one repeat, and where it starts.
    final k = h / strip.height;
    final period = strip.width * k;
    var start = side.anchor - strip.mid * period - side.shift * h;
    if (!side.once) {
      start -= ((start - from) / period).ceilToDouble() * period;
    }

    _text.colorFilter = side.ink(shade);
    canvas.save();
    canvas.translate(start, top);
    canvas.scale(k);
    if (side.once) {
      _text.shader = null;
      canvas.drawImage(image, Offset.zero, _text);
    } else {
      _text.shader = strip.shader;
      canvas.drawRect(
        Rect.fromLTRB(
          (from - start) / k,
          0,
          (to - start) / k,
          strip.height.toDouble(),
        ),
        _text,
      );
    }
    canvas.restore();

    if (strip.icons.isEmpty || side.strength < 0.004) return;
    _icon.colorFilter = side.iconFilter(punch, shade);
    final w = strip.iconWidth * period;
    final size = strip.iconHeight * h;
    final y = top + strip.iconTop * h;
    for (var i = 0; i < strip.icons.length; i++) {
      final picture = strip.icons[i].image;
      if (picture == null) continue;
      var x = start + strip.iconAt[i] * period;
      if (side.once) {
        canvas.drawImageRect(
          picture,
          _iconSource,
          Rect.fromLTWH(x, y, w, size),
          _icon,
        );
        continue;
      }
      x -= ((x + w - from) / period).floorToDouble() * period;
      for (; x < to; x += period) {
        canvas.drawImageRect(
          picture,
          _iconSource,
          Rect.fromLTWH(x, y, w, size),
          _icon,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_LanesPainter old) => old.lanes != lanes;
}
