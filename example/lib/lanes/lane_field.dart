/// All the maths of the moving lanes, without widgets. A port of
/// `site/gl/lanes.ts`.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show BlendMode, Color, ColorFilter;

import 'scenes.dart';
import 'spring.dart';
import 'strips.dart';

/// What happens: nothing to see, the menu opens or closes, or another place
/// opens.
enum Change { cut, menu, place }

/// How one lane gets its new text.
enum Turn { cut, roll, fade, flip, spin }

/// Where a turn begins.
enum TurnFrom { near, top, bottom, random }

/// Which way the lanes run.
enum RowFlow { mixed, left, right }

/// The letters of one kind of lane.
class Letters {
  const Letters(this.family, this.weight, [this.size = 1]);
  final String family;
  final double weight, size;
}

/// How the lanes look and move, apart from their text.
class LaneStyle {
  const LaneStyle({
    this.bold = const Letters('Geist', 800),
    this.little = const Letters('MonaSans', 480),
    this.title = const Letters('Geist', 800),
    this.gap = 1,
    this.rows = 10,
    this.small = 0.25,
    this.grow = 1.45,
    this.growPace = 1,
    this.growSwing = 0.22,
    this.growDim = 0,
    this.menuHeight = 1,
    this.menuOuterHeight = 0.5,
    this.icon = 0.94,
    this.punch = 1,
    this.pace = 1,
    this.step = 0.034,
    this.breathe = 0,
    this.away = 0,
  });
  final Letters bold, little, title;

  /// The space between phrases, 1 is the usual one.
  final double gap;

  /// How many big lanes the screen's diagonal has room for.
  final double rows;

  /// A small lane next to a big one.
  final double small;

  /// A menu lane under the pointer next to the others, how fast it grows, how
  /// far it swings and how dark the others get.
  final double grow, growPace, growSwing, growDim;

  /// Scale of the menu row heights, and of the rows around the menu.
  final double menuHeight, menuOuterHeight;

  /// Size of the app icons in cap heights, and their contrast.
  final double icon, punch;

  /// How fast lanes turn to another place, and the seconds from lane to lane.
  final double pace, step;

  /// How much they swell and shrink, 0 to 1.
  final double breathe;

  /// How far they move away from the pointer, in px.
  final double away;
}

class LaneMoves {
  const LaneMoves({
    this.turn = Turn.flip,
    this.from = TurnFrom.near,
    this.flow = RowFlow.mixed,
  });
  final Turn turn;
  final TurnFrom from;
  final RowFlow flow;
}

/// One face of a lane: its text, its colours and where the text is.
class Side {
  Side(this.items, this.once, this.shift, this.to)
    : bg = _list(to.bg),
      fg = _list(to.fg),
      strength = to.strength,
      bright = to.bright;

  static Float64List _list(Rgb c) =>
      Float64List(3)
        ..[0] = c.r
        ..[1] = c.g
        ..[2] = c.b;

  final List<LaneItem> items;
  final bool once;

  /// How far the text has run, in lane heights.
  double shift;

  /// u (px) of the first phrase at shift 0; it stays put when the lane grows.
  double anchor = 0;
  Strip? strip;

  /// The look the strip was last checked against.
  int version = 0;

  final Float64List bg, fg;
  double strength, bright;

  /// Colours it is fading to.
  LanePaint to;

  // What the painter keeps, so a frame allocates nothing when colours stand.
  int _bgArgb = -1, _fgArgb = -1, _tone = -1;
  Color _bg = const Color(0xFF000000);
  ColorFilter? _ink, _iconFilter;

  static int _argb(Float64List c, double k) =>
      0xFF000000 |
      (_byte(c[0] * k) << 16) |
      (_byte(c[1] * k) << 8) |
      _byte(c[2] * k);
  static int _byte(double v) =>
      v <= 0 ? 0 : (v >= 1 ? 255 : (v * 255 + 0.5).toInt());

  /// The colour of the lane, [shade] darker while it turns.
  Color background(double shade) {
    final argb = _argb(bg, shade);
    if (argb != _bgArgb) {
      _bgArgb = argb;
      _bg = Color(argb);
    }
    return _bg;
  }

  /// Turns the white letters of a strip into the letter colour.
  ColorFilter ink(double shade) {
    final argb = _argb(fg, shade);
    if (argb != _fgArgb || _ink == null) {
      _fgArgb = argb;
      _ink = ColorFilter.mode(Color(argb), BlendMode.srcIn);
    }
    return _ink!;
  }

  /// Strength, brightness and contrast of the app icons. Null for as they are.
  ColorFilter? iconFilter(double punch, double shade) {
    final s = (strength * 255).round();
    final b = (bright * shade * 255).round();
    final p = (punch * 100).round();
    if (s == 255 && b == 255 && p == 100) return null;
    final tone = s | (b << 9) | (p << 18);
    if (tone != _tone) {
      _tone = tone;
      final k = punch * bright * shade;
      final add = 0.5 * (1 - punch) * bright * shade * 255;
      _iconFilter = ColorFilter.matrix([
        k, 0, 0, 0, add, //
        0, k, 0, 0, add, //
        0, 0, k, 0, add, //
        0, 0, 0, strength, 0,
      ]);
    }
    return _iconFilter;
  }
}

class Lane {
  Lane(this.index, this.pace)
    : height = Spring(0, 1.2 - index.abs() * 0.02, 0.86);
  final int index;

  /// Lane heights per second, with its direction.
  final double pace;

  /// How it runs in this frame: it slows down before it runs back.
  double run = 0;
  final Spring height;

  /// Its height in this frame: the spring, and what breathing and the pointer
  /// add.
  double h = 0;
  final Spring turn = Spring(0, 1, 1);
  double wait = 0;
  Turn mode = Turn.cut;
  Side a = Side(const [], false, 0, _blank);
  Side? b;

  /// Distance of its middle from the middle of the screen.
  double v = 0;

  // What the painter needs in this frame.
  bool visible = false;
  bool showB = false;

  /// How far a flipping lane has gone round.
  double angle = 0;

  /// 0..1, how far face b has rolled or faded in.
  double roll = 0;
  double shade = 1;
}

/// Lanes on each side of the middle one.
const int _outer = 34;

/// The part of a lane that its letters cover.
const double _inkPart = 0.33;

/// Half the height of a title, relative to its lane.
const double _titlePart = 0.4;

/// All menu lanes are a little smaller when one can get bigger, up to this size.
const double _roomy = 2;

/// The space that titles keep to the edge of the screen, in px.
const double _edge = 12;

/// Seen behind turning lanes.
const Rgb behindRows = Rgb(0.2, 0.2, 0.21);

const _blank = LanePaint(Rgb.grey(0), Rgb.grey(0));

/// Half turns of a lane that spins.
const int _spin = 3;

/// Any number from 0 to 1, always the same one for the same lane.
double _chance(int i) => (math.sin(i * 12.9898 + 4.1) * 43758.5453).abs() % 1;

bool _same(List<LaneItem> a, List<LaneItem> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

class _Title {
  _Title(this.half, this.grow);
  final double half;
  double grow;
}

class LaneField {
  LaneField(this.strips) {
    strips.onchange = () => _version++;
    for (var i = -_outer; i <= _outer; i++) {
      // Neighbours of the same size run against each other, at slightly
      // different speeds.
      final pair = i >> 1;
      final way = pair.isEven ? 1 : -1;
      lanes.add(
        Lane(
          i,
          way *
              (i.isEven ? 0.36 + 0.06 * (pair % 3) : -0.8 - 0.12 * (pair % 3)),
        ),
      );
    }
  }

  final StripCache strips;
  final List<Lane> lanes = [];
  final Spring boost = Spring(0, 0.6, 1);

  /// What is seen behind the lanes while they turn.
  Rgb backdrop = behindRows;

  /// The angle that is set, and the one in this frame: it can lean towards the
  /// pointer.
  double base = -math.pi / 4;
  double angle = -math.pi / 4;
  final Spring lean = Spring(0, 0.7, 1);

  /// Where the pointer is, and how present it is from 0 to 1.
  double nearX = 0, nearY = 0, nearK = 0;
  double speed = 1;
  bool calm = false;
  LaneScene? scene;
  LaneStyle style = const LaneStyle();
  LaneMoves moves = const LaneMoves();

  /// Menu lane pointed at, or null.
  int? active;

  /// A running lane that waits, so its text can be hit, or null.
  int? held;

  /// Device pixels of one logical pixel, for the size of the strips.
  double scale = 1;

  double _extent = 1;
  double width = 1;
  double height = 1;

  /// Height at the top that belongs to the buttons.
  double head = 0;

  // Height of the menu lanes, of the lanes around them, and the line all titles
  // are centred on.
  double _menuSize = 1, _menuOuter = 1, _menuY = 0;
  bool _level = true;
  List<_Title> _titles = List.generate(menuLanes.length, (_) => _Title(1, 1));

  /// Where the middle lane is.
  final Spring _middle = Spring(0, 1.2, 0.9);

  /// Counts up when texts have to be drawn again.
  int _version = 1;
  int _redraw = 0;
  double _time = 0;

  /// The point along the lanes around which they grow.
  double _pivot = 0;

  /// 1 while the lanes may swell and give way, 0 around the menu.
  final Spring _loose = Spring(0, 0.9, 1);
  final List<Strip> _used = [];

  // -------------------------------------------------------------- geometry

  void resize(
    double width,
    double height, [
    double head = 0,
    LaneStyle? style,
  ]) {
    this.width = width;
    this.height = height;
    this.head = head;
    this.style = style ?? this.style;
    _version++;
    angle = base + lean.value;
    _extent = _spanAt(base);
    _aim(lanes.every((l) => l.height.value == 0), active != null);
  }

  /// The way across all lanes from one corner of the screen to the other.
  double _spanAt(double angle) =>
      width * math.sin(angle).abs() + height * math.cos(angle).abs();

  /// Height of a big lane.
  double get big => _extent / style.rows / (1 + style.small);

  double _sizeOf(int i) {
    if (!(scene?.menu ?? false)) return i.isEven ? big : big * style.small;
    if (i < -4 || i > 4) {
      return i.isEven ? _menuOuter : _menuOuter * style.small;
    }
    if (!i.isEven) return 0;
    final active = this.active;
    if (active == null) return _menuSize;
    // The growing lane takes its extra height from the other menu lanes.
    final grow = _title(active).grow;
    return _menuSize *
        (active == i ? grow : 1 - (grow - 1) / (menuLanes.length - 1));
  }

  /// Finds the largest lanes at which all titles are whole with their middles
  /// on one straight line through the free part of the screen.
  void _fitMenu(LaneScene scene) {
    final c = math.cos(base).abs();
    final s = math.sin(base).abs();
    final edge = math.min(30.0, width * 0.045);
    final w = width / 2 - edge;
    final h = (height - head) / 2 - edge * 0.5;
    final usual = math.min(style.grow, _roomy);
    var level = s > 0.3 ? double.infinity : 0.0;
    var upright = double.infinity;
    final type = _type(style.title);
    _titles = [
      for (final i in menuLanes)
        _Title(
          strips.measure(scene.text(i).firstOrNull?.text ?? '', type) / 2,
          style.grow,
        ),
    ];
    for (var idx = 0; idx < _titles.length; idx++) {
      final half = _titles[idx].half;
      final steps = (idx - (menuLanes.length - 1) / 2).abs();
      // Checked at the size a title has while it is pointed at.
      final x = (half * c + _titlePart * s) * usual;
      final y = (half * s + _titlePart * c) * usual;
      if (level > 0) {
        level = math.min(level, math.min(h / y, w / (steps / s + x)));
      }
      upright = math.min(upright, math.min(w / x, h / (steps / c + y)));
    }
    final size =
        math.min(math.max(level, upright), _extent * 0.13) * style.menuHeight;
    // Around them, smaller lanes fill the rest of the screen.
    _menuSize = size;
    _menuOuter = math.max(8, size * style.menuOuterHeight);
    _level = level >= upright;
    _menuY = head / 2;
    // A title that is whole at rest stays whole while it is big, so a long word
    // grows less than a short one.
    for (var idx = 0; idx < _titles.length; idx++) {
      final title = _titles[idx];
      bool whole(double grow) {
        // The lane also moves, because the others make room for it.
        final off =
            idx * (1 - (grow - 1) / (menuLanes.length - 1)) +
            grow / 2 -
            menuLanes.length / 2;
        final (from, to) = _room(
          _menuY * c + off * size,
          size * grow,
          title.half,
          base,
        );
        return from <= to;
      }

      if (whole(1)) {
        while (title.grow > 1 && !whole(title.grow)) {
          title.grow = math.max(1, title.grow - 0.02);
        }
      }
    }
  }

  _Title _title(int lane) => _titles[menuLanes.indexOf(lane)];

  /// From where to where along its lane the middle of a title can be, so that
  /// it is whole on the screen. The first is larger when there is no such place.
  (double, double) _room(double v, double h, double half, double angle) {
    final c = math.cos(angle);
    final s = math.sin(angle);
    final side = s.abs();
    final x = width / 2 - _edge - (half * c + _titlePart * side) * h;
    final y =
        (height - head) / 2 - _edge / 2 - (half * side + _titlePart * c) * h;
    final from = (v * s - x) / c;
    final to = (v * s + x) / c;
    if (side < 0.05) return (from, to);
    final middle = (_menuY - v * c) / s;
    return (math.max(from, middle - y / side), math.min(to, middle + y / side));
  }

  /// Where on its lane a title is centred.
  double _anchor(Lane lane) {
    final c = math.cos(angle);
    final s = math.sin(angle);
    final at = _level ? (_menuY - lane.v * c) / s : lane.v * s / c;
    final (from, to) = _room(lane.v, lane.h, _title(lane.index).half, angle);
    return from > to ? (from + to) / 2 : clampD(at, from, to);
  }

  /// Half the length of a menu title on a lane of height 1.
  double titleHalf(int lane) => _title(lane).half;

  /// Sends every lane towards its size for the current state.
  void _aim([bool instant = false, bool hover = false]) {
    final scene = this.scene;
    if (scene == null) return;
    if (scene.menu) _fitMenu(scene);
    // The 5-lane menu block stays pinned at its visual midpoint while a row
    // expands.
    final mid =
        scene.menu
            ? _menuY * math.cos(base) -
                _menuSize * (menuLanes.length / 2) +
                _sizeOf(-4) +
                _sizeOf(-2) +
                _sizeOf(0) / 2
            : 0.0;
    // The lanes and their middle move alike, so the edge of the block stands
    // still.
    final pace = 2.6 * style.growPace;
    final ratio = calm ? 1.0 : clampD(1 - style.growSwing, 0.15, 1);
    if (instant) {
      _middle.snap(mid);
    } else if (hover) {
      _middle.to(mid, pace, ratio);
    } else {
      _middle.to(mid, 1.2, 0.9);
    }
    for (final lane in lanes) {
      final target = _sizeOf(lane.index);
      if (instant) {
        lane.height.snap(target);
      } else if (hover && isMenuLane(lane.index)) {
        lane.height.to(target, pace, ratio);
      } else {
        lane.height.to(
          target,
          math.max(0.5, 1.2 - lane.index.abs() * 0.02),
          0.86,
        );
      }
    }
  }

  // ----------------------------------------------------------------- state

  /// Shows another set of texts, starting at lane [from] and running outwards.
  /// [again] lets the lanes turn even when their texts stay the same, [haste]
  /// is how much faster they turn than usual.
  void show(
    LaneScene scene,
    Change what, {
    int from = 0,
    bool again = false,
    double haste = 1,
    Rgb behind = behindRows,
  }) {
    backdrop = behind;
    this.scene = scene;
    active = null;
    held = null;
    _aim(what == Change.cut);
    final pace = style.pace * haste;
    final step = style.step / haste;
    final how =
        what == Change.cut
            ? Turn.cut
            : calm
            ? Turn.fade
            : what == Change.menu && moves.turn != Turn.fade
            ? Turn.roll
            : moves.turn;
    final flips = how == Turn.flip || how == Turn.spin;
    var first = 0, last = 0, count = 0;
    for (final l in lanes) {
      if (!_inView(l, _extent)) continue;
      if (count == 0) first = l.index;
      last = l.index;
      count++;
    }
    double later(int i) {
      if (what == Change.menu || moves.from == TurnFrom.near) {
        return (i - from).abs().toDouble();
      }
      if (moves.from == TurnFrom.top) {
        return math.max(0, i - first).toDouble();
      }
      if (moves.from == TurnFrom.bottom) {
        return math.max(0, last - i).toDouble();
      }
      return _chance(i) * count * 0.6;
    }

    for (final lane in lanes) {
      final next = _side(lane, scene);
      if (how == Turn.cut) {
        lane.a = next;
        lane.b = null;
        lane.turn.snap(0);
        lane.wait = 0;
        lane.run = _way(lane);
        continue;
      }
      if (lane.b != null &&
          lane.turn.value >= (lane.mode == Turn.spin ? 0.5 / _spin : 0.5)) {
        // Interrupted halfway: carry on from the side that is showing.
        lane.a = lane.b!;
        lane.turn.value = lane.mode == how && flips ? lane.turn.value - 1 : 0;
        lane.turn.velocity = 0;
      } else if (lane.b == null || lane.mode != how) {
        lane.turn.snap(0);
      }
      if (!again &&
          !flips &&
          lane.a.once == next.once &&
          _same(lane.a.items, next.items)) {
        // Same text: it runs on, and only its colour changes.
        lane.a.to = next.to;
        lane.b = null;
        lane.turn.snap(0);
        continue;
      }
      if (next.once && !calm) next.shift = lane.pace.sign * 1.4;
      lane.b = next;
      lane.mode = how;
      lane.wait =
          calm
              ? 0
              : later(lane.index) * step * (what == Change.menu ? 0.53 : 1);
      if (calm) {
        lane.turn.to(1, 1.6, 1);
      } else if (how == Turn.flip) {
        lane.turn.to(1, 0.74 * pace, 0.72);
      } else if (how == Turn.spin) {
        lane.turn.to(1, 0.46 * pace, 0.86);
      } else if (how == Turn.fade) {
        lane.turn.to(1, 0.7 * pace, 1);
      } else {
        lane.turn.to(1, 1.05 * pace, 0.95);
      }
    }
  }

  /// Changes only the colours.
  void recolor(LaneScene scene) {
    this.scene = scene;
    for (final lane in lanes) {
      (lane.b ?? lane.a).to = scene.color(lane.index);
    }
  }

  /// The textures a scene will need, to be drawn ahead one by one.
  List<StripWish> wishes(LaneScene scene) {
    final out = <String, StripWish>{};
    for (final lane in lanes) {
      // The menu must be laid out before its titles have a size.
      if (scene.menu && isMenuLane(lane.index)) continue;
      final w = _wish(_side(lane, scene), lane);
      out[w.key] = w;
    }
    return out.values.toList();
  }

  void point(int? index) {
    if (active == index) return;
    active = index;
    _aim(false, true);
  }

  /// Distance of a screen point from the middle lane.
  double _across(double x, double y) =>
      -(x - width / 2) * math.sin(angle) + (y - height / 2) * math.cos(angle);

  /// How bright the lanes are around a screen point, 0 to 1, no matter which
  /// letters are passing.
  double brightness(double x, double y, double reach) {
    final v = _across(x, y);
    var sum = 0.0, all = 0.0;
    for (final lane in lanes) {
      final half = lane.h / 2;
      final part =
          math.min(lane.v + half, v + reach) -
          math.max(lane.v - half, v - reach);
      if (part <= 0) continue;
      final side = lane.b != null && lane.turn.value > 0.5 ? lane.b! : lane.a;
      sum += part * lerpD(side.bg[1], side.fg[1], side.once ? 0 : _inkPart);
      all += part;
    }
    return all > 0 ? sum / all : 0;
  }

  /// Menu lane under a screen point.
  int? laneAt(double x, double y) {
    if (!(scene?.menu ?? false)) return null;
    final v = _across(x, y);
    for (final i in menuLanes) {
      if ((v - lane(i).v).abs() <= lane(i).h / 2) return i;
    }
    return null;
  }

  /// The phrase under a screen point and the lane it is on. Null between two
  /// phrases, and while a lane turns.
  ({int lane, String text})? textAt(double x, double y) {
    final v = _across(x, y);
    Lane? hit;
    for (final l in lanes) {
      if (l.h > 0.5 && (v - l.v).abs() <= l.h / 2) {
        hit = l;
        break;
      }
    }
    if (hit == null) return null;
    // A lane is as good as turned a while before its spring is still.
    final side =
        hit.b == null
            ? hit.a
            : ((1 - hit.turn.value).abs() < 0.02 ? hit.b : null);
    final strip = side?.strip;
    if (side == null || strip == null || side.once) return null;
    final u =
        (x - width / 2) * math.cos(angle) + (y - height / 2) * math.sin(angle);
    final at =
        strip.mid + (side.shift + (u - side.anchor) / hit.h) / strip.aspect;
    final part = at - at.floorToDouble();
    for (var i = 0; i * 2 < strip.spans.length; i++) {
      if (part >= strip.spans[i * 2] && part <= strip.spans[i * 2 + 1]) {
        return (lane: hit.index, text: side.items[i].text);
      }
    }
    return null;
  }

  Lane lane(int index) => lanes[index + _outer];

  /// How fast it runs, and which way.
  double _way(Lane lane) =>
      moves.flow == RowFlow.mixed
          ? lane.pace
          : lane.pace.abs() * (moves.flow == RowFlow.left ? -1 : 1);

  bool get busy {
    for (final l in lanes) {
      if (l.b != null) return true;
    }
    return false;
  }

  Side _side(Lane lane, LaneScene scene) {
    final i = lane.index;
    final once = scene.menu && isMenuLane(i);
    // Lanes start at different places, so the same text never lines up.
    return Side(scene.text(i), once, once ? 0 : i * 1.37, scene.color(i));
  }

  StripType _type(Letters l) =>
      StripType(l.family, l.weight, l.size, style.gap, style.icon);

  /// The texture a side needs: sharp at the size it is shown at, in steps, so
  /// small changes reuse it.
  StripWish _wish(Side side, Lane lane) {
    final i = lane.index;
    final css =
        side.once
            ? _menuSize * _title(i).grow
            : i.isEven
            ? big
            : big * style.small;
    final px = math.max(
      16,
      (math.min(css * scale, side.once ? 1024 : 288) / 16).ceil() * 16,
    );
    return StripWish(
      side.items,
      px,
      base,
      side.once,
      _type(
        side.once
            ? style.title
            : i.isEven
            ? style.bold
            : style.little,
      ),
    );
  }

  void _face(Side side, Lane lane) {
    final strip = side.strip;
    if (strip == null || strip.image == null) {
      side.strip = strips.get(_wish(side, lane));
      side.version = _version;
    } else if (side.version != _version) {
      // After a change of size or font the old texture stays until its new one
      // is drawn, one per frame.
      final wish = _wish(side, lane);
      if (strip.key == wish.key) {
        side.version = _version;
      } else if (strips.has(wish) || _redraw-- > 0) {
        side.strip = strips.get(wish);
        side.version = _version;
      }
    }
    _used.add(side.strip!);
  }

  // ----------------------------------------------------------------- frame

  /// Moves everything [dt] seconds on, and says which lanes are to be painted.
  void update(double dt) {
    final scene = this.scene;
    if (scene == null) return;
    boost.step(dt);
    _middle.step(dt);
    _redraw = 1;
    _time += dt;
    // Titles are laid out for the angle that is set.
    if (scene.menu || calm) lean.target = 0;
    angle = base + lean.step(dt);
    final span = _spanAt(angle);
    final drift = calm ? 0.0 : speed * scene.drift + boost.value;
    final fade = 1 - math.exp(-dt * 7);
    final swing = 1 - math.exp(-dt * 3.5);
    final dark = scene.menu && active != null ? 1 - style.growDim : 1.0;

    for (final lane in lanes) {
      lane.height.step(dt);
      lane.run = lerpD(
        lane.run,
        lane.index == held ? 0 : _way(lane),
        lane.index == held ? fade : swing,
      );
      if (lane.b != null) {
        if (lane.wait > 0) {
          lane.wait -= dt;
        } else {
          lane.turn.step(dt);
          if (lane.turn.settled ||
              ((lane.mode == Turn.roll || lane.mode == Turn.fade) &&
                  lane.turn.value > 0.9995)) {
            lane.a = lane.b!;
            lane.b = null;
            lane.turn.snap(0);
          }
        }
      }
      _move(lane, lane.a, dt, drift, fade, dark);
      final b = lane.b;
      if (b != null) _move(lane, b, dt, drift, fade, dark);
    }
    _place(dt);

    _used.clear();
    for (final lane in lanes) {
      lane.visible = _inView(lane, span);
      if (!lane.visible) continue;
      final next = lane.b;
      if (lane.a.once) lane.a.anchor = _anchor(lane);
      if (next != null && next.once) next.anchor = _anchor(lane);
      _face(lane.a, lane);
      lane.showB = next != null && lane.wait <= 0;
      if (lane.showB) _face(next!, lane);
      final t = lane.turn.value;
      lane.angle =
          !lane.showB
              ? 0
              : lane.mode == Turn.flip
              ? t * math.pi
              : lane.mode == Turn.spin
              ? t * math.pi * _spin
              : 0;
      lane.roll =
          lane.showB && (lane.mode == Turn.roll || lane.mode == Turn.fade)
              ? clampD(t, 0, 1)
              : 0;
      lane.shade = 1 - 0.4 * math.sin(lane.angle).abs();
    }
    strips.tick(_used);
  }

  void _move(
    Lane lane,
    Side side,
    double dt,
    double drift,
    double fade,
    double dark,
  ) {
    // Titles glide to their place and stay there; everything else keeps running.
    if (side.once) {
      side.shift *= math.exp(-dt * 5.5);
    } else {
      side.shift -= drift * lane.run * dt;
    }
    final light = lane.index == active ? 1.0 : dark;
    final to = side.to;
    side.bg[0] = lerpD(side.bg[0], to.bg.r * light, fade);
    side.bg[1] = lerpD(side.bg[1], to.bg.g * light, fade);
    side.bg[2] = lerpD(side.bg[2], to.bg.b * light, fade);
    side.fg[0] = lerpD(side.fg[0], to.fg.r * light, fade);
    side.fg[1] = lerpD(side.fg[1], to.fg.g * light, fade);
    side.fg[2] = lerpD(side.fg[2], to.fg.b * light, fade);
    side.strength = lerpD(side.strength, to.strength, fade);
    side.bright = lerpD(side.bright, to.bright * light, fade);
  }

  bool _inView(Lane lane, double span) =>
      lane.h >= 0.5 && lane.v.abs() - lane.h * 0.75 <= span / 2;

  /// Stacks the lanes outwards from the middle one.
  void _place(double dt) {
    var value = _middle.value;
    final breathe = style.breathe;
    final away = style.away;
    final menu = scene?.menu ?? false;
    _loose.target = menu || calm ? 0 : 1;
    final free = _loose.step(dt);
    if (away > 0 && nearK > 0.01) {
      _turnAround(
        (nearX - width / 2) * math.cos(angle) +
            (nearY - height / 2) * math.sin(angle),
        dt,
      );
    }
    for (final lane in lanes) {
      final h = math.max(lane.height.value, 0.0);
      // Two slow waves that never meet in the same way.
      final swell =
          breathe > 0 && free != 0
              ? breathe *
                  free *
                  (0.2 * math.sin(_time * 0.62 + lane.index * 0.8) +
                      0.12 * math.sin(_time * 0.37 - lane.index * 1.9))
              : 0.0;
      lane.h = h * (1 + swell);
    }
    if (menu) value += _steady();
    lanes[_outer].v = value;
    for (var side = -1; side <= 1; side += 2) {
      var v = value + lanes[_outer].h / 2 * side;
      for (var i = _outer + side; i >= 0 && i < lanes.length; i += side) {
        final h = lanes[i].h;
        lanes[i].v = v + h / 2 * side;
        v += h * side;
      }
    }
    final push = away * nearK * free;
    if (push < 0.1) return;
    // Near the pointer both edges of a lane move away from it, and further off
    // the lanes get closer.
    final at = _across(nearX, nearY);
    final reach = math.max(big * 1.5, push * 1.6);
    double map(double v) {
      final d = (v - at) / reach;
      return v + push * 1.6 * d * math.exp(-d * d * 0.5);
    }

    for (final lane in lanes) {
      final top = map(lane.v - lane.h / 2);
      final end = map(lane.v + lane.h / 2);
      lane.v = (top + end) / 2;
      lane.h = math.max(end - top, 0);
    }
  }

  /// A menu lane that swings a lot would get smaller than nothing. The others
  /// give that back, so the edges of the menu stand still. Returns how far the
  /// middle lane moves for it.
  double _steady() {
    var negative = false;
    var want = 0.0, have = 0.0;
    for (final i in menuLanes) {
      final l = lane(i);
      if (l.height.value < 0) negative = true;
      want += l.height.value;
      have += l.h;
    }
    if (!negative) return 0;
    final share = want / have;
    for (final i in menuLanes) {
      lane(i).h *= share;
    }
    double off(int i) => lane(i).h - lane(i).height.value;
    return off(-4) + off(-2) + off(0) / 2;
  }

  /// Moves the point around which running texts grow, without moving the texts
  /// themselves.
  void _turnAround(double to, double dt) {
    final next = lerpD(_pivot, to, 1 - math.exp(-dt * 9));
    for (final lane in lanes) {
      if (lane.h < 0.5) continue;
      final a = lane.a;
      final b = lane.b;
      if (!a.once) {
        a.shift += (next - a.anchor) / lane.h;
        a.anchor = next;
      }
      if (b != null && !b.once) {
        b.shift += (next - b.anchor) / lane.h;
        b.anchor = next;
      }
    }
    _pivot = next;
  }
}
