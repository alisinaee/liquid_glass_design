/// The film of Studio: every value it shows as a function of the second, and nothing else.
///
/// Lengths are in design units around the middle of the set, made for 390 by 720, or for
/// 760 by 720 on a wide screen. See [Stage].
library;

import 'dart:math' as math;
import 'dart:ui';

import 'rig.dart';

/// How long the film is before it starts over.
const double filmLength = 45;

/// A chapter: when it starts, what it says, and the second that stands for it.
typedef Chapter = ({double start, String name, String caption, double still});

const List<Chapter> chapters = <Chapter>[
  (start: 0, name: 'Dark', caption: 'First, there is only light.', still: 5.6),
  (start: 7, name: 'The drop', caption: 'Then, a single drop.', still: 10.7),
  (start: 14, name: 'The form', caption: 'Light finds its shape.', still: 19.4),
  (start: 22, name: 'The parts', caption: 'One glass, many parts.', still: 27),
  (
    start: 30,
    name: 'Lights up',
    caption: 'Lights up. Then, colour.',
    still: 32.4,
  ),
  (start: 38, name: 'Yours', caption: 'Now the studio is yours.', still: 41.4),
];

int chapterAt(double t) {
  int at = 0;
  for (int i = 0; i < chapters.length; i++) {
    if (t >= chapters[i].start) at = i;
  }
  return at;
}

/// How many pieces of glass there are, from the first second to the last.
const int pieceCount = 6;

/// What a piece carries.
enum Part { none, card, toggle, tabs, player, dial, liquid, glass, design }

/// The place of the set on a screen.
class Stage {
  Stage(this.size, {double? unit, Offset? middle})
    : wide = size.width > size.height * 1.15,
      unit =
          unit ??
          math
              .min(
                size.width / (size.width > size.height * 1.15 ? 780 : 390),
                size.height / (size.width > size.height * 1.15 ? 660 : 720),
              )
              .clamp(0.4, 1.6),
      middle = middle ?? Offset(size.width / 2, size.height * 0.45);

  final Size size;
  final bool wide;

  /// Logical pixels per design unit.
  final double unit;
  final Offset middle;

  Offset toScreen(Offset design) => middle + design * unit;
  Offset toDesign(Offset screen) => (screen - middle) / unit;

  /// The half axes of the rail that the lamps run on, in design units.
  Size get rail => wide ? const Size(420, 282) : const Size(182, 306);

  /// Where a lamp is, [degrees] clockwise from above.
  Offset lamp(double degrees) {
    final double a = degrees * math.pi / 180;
    return Offset(math.sin(a) * rail.width, -math.cos(a) * rail.height);
  }

  /// The angle of the rail that is nearest to [design].
  double angleOf(Offset design) =>
      math.atan2(design.dx / rail.width, -design.dy / rail.height) *
      180 /
      math.pi;
}

/// One piece of glass in one frame.
class Pose {
  const Pose(this.x, this.y, this.w, this.h, [this.r = 999, this.n = 2]);

  final double x, y, w, h;

  /// The corner radius; large for round ends.
  final double r;

  /// The exponent of the corners.
  final double n;

  double get radius => math.min(r, math.min(w, h) / 2);

  static Pose lerp(Pose a, Pose b, double t) => Pose(
    a.x + (b.x - a.x) * t,
    a.y + (b.y - a.y) * t,
    math.max(1, a.w + (b.w - a.w) * t),
    math.max(1, a.h + (b.h - a.h) * t),
    math.max(0, a.radius + (b.radius - a.radius) * t),
    a.n + (b.n - a.n) * t.clamp(0.0, 1.0),
  );
}

/// Everything the film shows at one second.
class FilmFrame {
  late final List<Pose> pieces;
  late final List<Part> parts;

  /// How visible what each piece carries is.
  late final List<double> content;

  /// Degrees and strength of the key, the fill and the rim lamp.
  late final List<double> lampAngle, lampPower;

  /// 0 the black studio, 1 the white cyclorama.
  late final double day;

  /// How bright the cyan, the magenta and the amber tube are.
  late final List<double> neon;

  /// How much of the art stands behind, and how far it is out of focus.
  late final double art, focus;

  /// The strip softbox: where it is and how warm.
  late final double softX, soft;

  /// The mirror floor, the strips above it, and the rings of the drop.
  late final double floor, strips, ripple, rippleAge;

  /// How bright the edges of the glass are.
  late final double edge;

  /// The parts, as the film uses them: the iris, the colour of the key light, the fill lamp
  /// and the place of the light sequence.
  late final double iris, kelvin, fill, sequence;

  /// The camera.
  late final Offset pan;
  late final double zoom;

  late final double letterbox;

  /// How close pieces come before they flow together.
  late final double spacing;

  late final int chapter;
  late final double caption;
}

double _smooth(double u) => u * u * u * (u * (u * 6 - 15) + 10);

// A spring that is let go, and ends exactly where it should.
double _spring(double u) {
  double s(double v) => 1 - math.exp(-6 * v) * math.cos(8.5 * v);
  return s(u) + u * (1 - s(1));
}

enum _Ease { smooth, fall, out, spring }

double _ease(_Ease e, double u) => switch (e) {
  _Ease.smooth => _smooth(u),
  _Ease.fall => u * u,
  _Ease.out => 1 - (1 - u) * (1 - u) * (1 - u),
  _Ease.spring => _spring(u),
};

// A value over time: pairs of second and value, eased from one to the next.
double _track(double t, List<double> keys) {
  if (t <= keys[0]) return keys[1];
  for (int i = 2; i < keys.length; i += 2) {
    if (t <= keys[i]) {
      final double u = (t - keys[i - 2]) / (keys[i] - keys[i - 2]);
      return keys[i - 1] + (keys[i + 1] - keys[i - 1]) * _smooth(u);
    }
  }
  return keys.last;
}

// From its second on a piece is on the way to [pose], and arrives at [at].
class _Key {
  const _Key(this.at, this.pose, [this.ease = _Ease.smooth]);

  final double at;
  final Pose pose;
  final _Ease ease;
}

Pose _follow(double t, List<_Key> keys) {
  if (t <= keys.first.at) return keys.first.pose;
  for (int i = 1; i < keys.length; i++) {
    if (t <= keys[i].at) {
      final _Key a = keys[i - 1], b = keys[i];
      return Pose.lerp(
        a.pose,
        b.pose,
        _ease(b.ease, (t - a.at) / (b.at - a.at)),
      );
    }
  }
  return keys.last.pose;
}

/// The floor of the set, in design units below the middle.
const double floorY = 190;

// The object that is only seen by its rim, in the dark.
const Pose _object = Pose(0, -20, 226, 312, 110, 2.6);

// The places of the parts: card, toggle, tab bar, player, dial and the sixth.
List<Pose> _parts(bool wide) => wide
    ? const <Pose>[
        Pose(-184, 0, 268, 330, 44, 4.5),
        Pose(54, 72, 142, 74),
        Pose(150, 190, 320, 66),
        Pose(150, -62, 320, 98, 38, 4),
        Pose(244, 70, 126, 126),
        Pose(-184, 40, 60, 60),
      ]
    : const <Pose>[
        Pose(0, -172, 308, 160, 38, 4.5),
        Pose(-79, 2, 146, 74),
        Pose(0, 232, 286, 64),
        Pose(0, 134, 308, 86, 36, 4),
        Pose(83, 2, 126, 126),
        Pose(0, -160, 50, 50),
      ];

// The words of the title, and where the other pieces hide in them.
List<Pose> _title(bool wide) => wide
    ? const <Pose>[
        Pose(-232, -10, 262, 132, 58, 3),
        Pose(-140, -10, 60, 60),
        Pose(10, -10, 232, 132, 58, 3),
        Pose(260, -10, 278, 132, 58, 3),
        Pose(126, -10, 70, 70),
        Pose(20, -10, 50, 50),
      ]
    : const <Pose>[
        Pose(0, -110, 296, 108, 52, 3),
        Pose(0, -55, 60, 60),
        Pose(0, -6, 296, 108, 52, 3),
        Pose(0, 98, 296, 108, 52, 3),
        Pose(0, 46, 60, 60),
        Pose(0, 0, 50, 50),
      ];

List<List<_Key>> _script(bool wide) {
  final List<Pose> p = _parts(wide), w = _title(wide);
  // Where a piece waits inside a bigger one.
  const Pose inside = Pose(0, -20, 60, 60);
  Pose drop(double y, [double s = 30]) => Pose(0, y, s, s);
  // The form of the third chapter, and the lens that goes round it.
  final Pose slab = wide
      ? const Pose(-72, -14, 268, 330, 58, 4.5)
      : const Pose(-58, -34, 182, 292, 52, 4.5);
  Pose lens(double x, double y) =>
      wide ? Pose(x * 1.7, y, 172, 172) : Pose(x, y, 124, 124);
  const Pose core = Pose(-58, -34, 70, 70);
  _Key k(double at, Pose pose, [_Ease e = _Ease.smooth]) => _Key(at, pose, e);
  List<_Key> part(int i, double from, List<_Key> before) => <_Key>[
    ...before,
    k(from + 22, before.last.pose),
    k(from + 24.6, p[i], _Ease.spring),
    // A slow drift of each, so that the set stays alive.
    k(30 + from, p[i]),
    k(34 + from, Pose(p[i].x, p[i].y - 5, p[i].w, p[i].h, p[i].r, p[i].n)),
    k(37.4 + from, p[i]),
    k(39.8 + from, w[i], _Ease.spring),
    k(43.4 + from * 0.3, w[i]),
    k(45, i == 0 ? _object : inside),
  ];
  return <List<_Key>>[
    // The first: the object, the drop, the slab, the card, "Liquid".
    part(0, 0, <_Key>[
      k(0, _object),
      k(6.4, _object),
      k(8.2, const Pose(0, -224, 92, 92)),
      k(9.2, const Pose(0, -232, 84, 100)),
      k(11.35, const Pose(0, 128, 72, 124), _Ease.fall),
      k(11.65, const Pose(0, 171, 232, 38), _Ease.out),
      k(12.5, const Pose(0, 145, 100, 90), _Ease.spring),
      k(13.3, const Pose(0, 160, 150, 60)),
      k(14.2, const Pose(0, 136, 130, 108)),
      k(16.6, slab, _Ease.spring),
      k(21.6, slab),
    ]),
    // The second: the tail of the drop, a splash, the toggle.
    part(1, 0.25, <_Key>[
      k(0, inside),
      k(6.4, inside),
      k(8.2, drop(-232, 48)),
      k(9.2, drop(-282, 32)),
      k(11.35, drop(38, 27), _Ease.fall),
      k(11.75, drop(171, 28), _Ease.out),
      k(12.5, const Pose(-128, 78, 26, 26), _Ease.out),
      k(13.4, const Pose(-150, 178, 32, 20), _Ease.fall),
      k(14.2, const Pose(-44, 152, 44, 44)),
      k(16.4, core),
      k(21.6, core),
    ]),
    // The third: the jet of the splash, the tab bar, "Glass".
    part(2, 0.55, <_Key>[
      k(0, inside),
      k(6.4, inside),
      k(8.2, drop(-226)),
      k(9.2, drop(-236)),
      k(11.35, drop(128), _Ease.fall),
      k(11.7, drop(171), _Ease.out),
      k(12.6, const Pose(2, -14, 42, 60), _Ease.out),
      k(13.6, drop(164, 42), _Ease.fall),
      k(14.2, drop(150, 42)),
      k(16.4, core),
      k(21.6, core),
    ]),
    // The fourth: another drop of the splash, the player, "Design".
    part(3, 0.4, <_Key>[
      k(0, inside),
      k(6.4, inside),
      k(8.2, drop(-226)),
      k(9.2, drop(-236)),
      k(11.35, drop(146), _Ease.fall),
      k(11.75, drop(178, 16), _Ease.out),
      k(12.55, const Pose(112, 100, 20, 20), _Ease.out),
      k(13.35, const Pose(134, 180, 26, 16), _Ease.fall),
      k(14.2, const Pose(38, 154, 36, 36)),
      k(16.4, core),
      k(21.6, core),
    ]),
    // The fifth: the lens, and then the dial.
    part(4, 0.1, <_Key>[
      k(0, inside),
      k(6.4, inside),
      k(8.2, drop(-226)),
      k(9.2, drop(-236)),
      k(11.35, drop(146), _Ease.fall),
      k(11.65, drop(176), _Ease.out),
      k(14.6, drop(140)),
      k(17.2, lens(107, 66), _Ease.spring),
      k(19.4, lens(105, -92)),
      k(21.6, lens(78, 84)),
    ]),
    // The sixth waits inside the others.
    part(5, 0.2, <_Key>[
      k(0, inside),
      k(6.4, inside),
      k(8.2, drop(-226)),
      k(9.2, drop(-236)),
      k(11.35, drop(146), _Ease.fall),
      k(11.65, drop(176), _Ease.out),
      k(14.2, drop(160)),
      k(16.4, core),
      k(21.6, core),
    ]),
  ];
}

final Map<bool, List<List<_Key>>> _scripts = <bool, List<List<_Key>>>{};

// One soft dip while a tube catches: never a flash.
double _ignite(double t, double at) => _track(t, <double>[
  at, 0, at + 0.35, 0.55, at + 0.6, 0.3, at + 1.5, 1, //
  43.4, 1, 44.6, 0,
]);

/// The film at second [t], which goes round. [wide] for a screen that is wider than high.
FilmFrame filmAt(double t, {required bool wide}) {
  t %= filmLength;
  final List<List<_Key>> script = _scripts[wide] ??= _script(wide);
  final FilmFrame f = FilmFrame();
  f.chapter = chapterAt(t);
  final double from = chapters[f.chapter].start;
  final double to = f.chapter + 1 < chapters.length
      ? chapters[f.chapter + 1].start
      : filmLength;
  f.caption = _track(t, <double>[
    from + 0.5, 0, from + 1.5, 1, to - 0.8, 1, to - 0.05, 0, //
  ]);

  f.pieces = <Pose>[for (final List<_Key> k in script) _follow(t, k)];
  const List<Part> first = <Part>[
    Part.card,
    Part.toggle,
    Part.tabs,
    Part.player,
    Part.dial,
    Part.none,
  ];
  const List<Part> last = <Part>[
    Part.liquid,
    Part.none,
    Part.glass,
    Part.design,
    Part.none,
    Part.none,
  ];
  f.parts = t < 38.2 ? first : last;
  f.content = <double>[
    for (int i = 0; i < pieceCount; i++)
      t < 38.2
          // It appears only when a shape is nearly there.
          ? _track(t, <double>[
              23.9 + i * 0.22, 0, 24.9 + i * 0.22, 1, 37.4, 1, 38, 0, //
            ])
          : _track(t, <double>[
              39.3 + i * 0.2, 0, 40.3 + i * 0.2, 1, 42.9, 1, 43.5, 0, //
            ]),
  ];

  f.lampAngle = <double>[
    _track(t, <double>[
      0, -112, 7, -44, 14, -36, 18, 44, 22, -58, 30, -40, 38, -48, //
      42, -34, 45, -112,
    ]),
    _track(t, <double>[
      0, 112, 14, 100, 18, 140, 22, 76, 30, 96, 38, 72, 45, 112, //
    ]),
    _track(t, <double>[
      0, 150, 7, 128, 14, 156, 18, 226, 22, 142, 30, 160, 38, 136, //
      45, 150,
    ]),
  ];
  f.lampPower = <double>[
    _track(t, <double>[1.4, 0, 4.6, 1, 43.6, 1, 45, 0]),
    _track(t, <double>[4.5, 0, 6.5, 0.35, 14, 0.4, 16, 0.8, 43.6, 0.8, 45, 0]),
    _track(t, <double>[3, 0, 5.5, 0.55, 14, 0.6, 16, 1, 43.6, 1, 45, 0]),
  ];
  f.day = _track(t, <double>[30.2, 0, 31.5, 1, 33.5, 1, 34.8, 0]);
  f.neon = <double>[_ignite(t, 34.3), _ignite(t, 34.9), _ignite(t, 35.6)];
  f.art = _track(t, <double>[
    14, 0, 16.4, 1, 22, 1, 23.5, 0.55, 30, 0.55, 31.4, 0.9, 34.4, 0.35, //
    38, 0.35, 39.4, 0,
  ]);
  f.focus = _track(t, <double>[
    14, 30, 17, 2, 21.4, 2, 23.6, 18, 30, 16, 31.6, 3, 34, 3, 36, 14, //
    45, 30,
  ]);
  f.softX = _track(t, <double>[
    0, -330, 1, -300, 6.6, -62, 9, -176, 13, -170, 17, -206, 22, -190, //
    45, -330,
  ]);
  f.soft = _track(t, <double>[
    0.4, 0, 3.6, 1, 8.5, 0.5, 13, 0.4, 16, 0.55, 22, 0.45, 24, 0.18, //
    34, 0.18, 35, 0,
  ]);
  f.floor = _track(t, <double>[
    0, 0.7, 7, 1, 14, 1, 21.8, 0.6, 23.4, 0, //
    43.4, 0, 45, 0.7,
  ]);
  f.strips = _track(t, <double>[6.6, 0, 8.8, 1, 14, 1, 17, 0.4, 22, 0]);
  f.rippleAge = math.max(0, t - 11.45);
  f.ripple = _track(t, <double>[11.4, 0, 11.6, 1, 15, 0.5, 17.5, 0]);
  f.edge = _track(t, <double>[1.6, 0, 4.4, 1, 43.8, 1, 45, 0]);
  f.zoom = _track(t, <double>[
    0, 1, 7, 1.05, 9, 0.96, 11.4, 1.08, 13.8, 1.12, 17, 1.03, 22, 1.07, //
    24.6, 1, 30, 1.03, 38, 1, 43.4, 1.04, 45, 1,
  ]);
  f.pan = Offset(
    _track(t, <double>[0, 0, 7, 8, 14, 0, 18, -10, 22, 10, 30, 0, 45, 0]),
    _track(t, <double>[
      0, 0, 7.6, 0, 9.4, 26, 11.5, -20, 14, -14, 17, 0, 45, 0, //
    ]),
  );
  f.letterbox = _track(t, <double>[38.4, 1, 40.6, 0, 43.4, 0, 44.8, 1]);
  // Parts stand apart; the drop and the words reach far for each other.
  f.spacing = _track(t, <double>[
    0, 22, 21.8, 22, 23, 13, 37.6, 13, 39.4, 24, 43.6, 24, 45, 22, //
  ]);
  f.iris = _track(t, <double>[
    25.4, restingIris, 26.8, 0.08, 28.4, 0.62, 29.8, restingIris, //
  ]);
  f.kelvin = _track(t, <double>[
    25.8, 5600, 27.4, 3600, 29.2, 6600, 30.6, 5600, //
  ]);
  f.fill = _track(t, <double>[27.6, 1, 28, 0, 28.9, 0, 29.3, 1]);
  f.sequence = t < 24 || t >= 38 ? 0 : (t - 24) / 14;
  return f;
}
