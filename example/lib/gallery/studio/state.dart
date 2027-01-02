/// What the studio shows, as plain data: the look, the glasses and the scene, their way into
/// an address and back, and the Dart code of them.
library;

import 'package:flutter/foundation.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';

/// The tabs of the inspector.
enum StudioTab { looks, adjust, code }

/// What stands on the stage: bare glass, or a piece of UI made of it.
enum StudioSubject {
  shapes('Shapes'),
  card('Card'),
  controls('Controls'),
  player('Player');

  const StudioSubject(this.label);

  final String label;
}

/// One value of [GlassOpticalSpec] as a control.
@immutable
class SpecParam {
  const SpecParam(
    this.key,
    this.name,
    this.label,
    this.help,
    this.min,
    this.max,
    this.digits,
    this.unit,
    this.group,
    this.get,
    this.put,
  );

  /// In the address.
  final String key;

  /// In the code.
  final String name;
  final String label;
  final String help;
  final double min;
  final double max;
  final int digits;
  final String unit;

  /// The part of "All values" that it is in.
  final String group;
  final double Function(GlassOpticalSpec s) get;
  final GlassOpticalSpec Function(GlassOpticalSpec s, double v) put;

  double get initial => get(const GlassOpticalSpec());

  /// [v] within the range and with no more decimals than are shown.
  double round(double v) =>
      double.parse(v.clamp(min, max).toStringAsFixed(digits));

  bool same(double a, double b) =>
      a.toStringAsFixed(digits) == b.toStringAsFixed(digits);

  String text(double v) => '${number(v, digits)}$unit';
}

/// [v] with at most [digits] decimals and no zeros at the end.
String number(double v, [int digits = 2]) {
  String s = v.toStringAsFixed(digits);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return s == '-0' ? '0' : s;
}

/// Every value of the look. The superellipse exponent is also given to the surface itself.
final List<SpecParam> specParams = <SpecParam>[
  SpecParam(
    'bs',
    'blurSigma',
    'Blur',
    'Softness in the middle of the glass.',
    0,
    40,
    1,
    ' px',
    'Blur',
    (s) => s.blurSigma,
    (s, v) => s.copyWith(blurSigma: v),
  ),
  SpecParam(
    'rb',
    'rimBlurSigma',
    'Rim blur',
    'Softness on the rim.',
    0,
    20,
    1,
    ' px',
    'Blur',
    (s) => s.rimBlurSigma,
    (s, v) => s.copyWith(rimBlurSigma: v),
  ),
  SpecParam(
    'cw',
    'clearWidth',
    'Clear rim',
    'How far the blur takes to grow from the edge.',
    0,
    200,
    0,
    ' px',
    'Blur',
    (s) => s.clearWidth,
    (s, v) => s.copyWith(clearWidth: v),
  ),
  SpecParam(
    'ew',
    'edgeWidth',
    'Edge width',
    'Width of the bevel that bends light.',
    0,
    140,
    0,
    ' px',
    'Edge',
    (s) => s.edgeWidth,
    (s, v) => s.copyWith(edgeWidth: v),
  ),
  SpecParam(
    'eb',
    'edgeBend',
    'Edge bend',
    'How far the bevel moves the picture.',
    0,
    200,
    0,
    ' px',
    'Edge',
    (s) => s.edgeBend,
    (s, v) => s.copyWith(edgeBend: v),
  ),
  SpecParam(
    'ec',
    'edgeCurve',
    'Edge curve',
    'Shape of the bevel’s slope.',
    0.5,
    5,
    1,
    '',
    'Edge',
    (s) => s.edgeCurve,
    (s, v) => s.copyWith(edgeCurve: v),
  ),
  SpecParam(
    'rf',
    'reflect',
    'Reflection',
    'What the edge mirrors from inside.',
    0,
    1,
    2,
    '',
    'Edge',
    (s) => s.reflect,
    (s, v) => s.copyWith(reflect: v),
  ),
  SpecParam(
    'pr',
    'prism',
    'Prism',
    'Colours part at the rim.',
    0,
    1,
    2,
    '',
    'Edge',
    (s) => s.prism,
    (s, v) => s.copyWith(prism: v),
  ),
  SpecParam(
    'sp',
    'split',
    'Split',
    'How much further the colours part.',
    0,
    1,
    2,
    '',
    'Edge',
    (s) => s.split,
    (s, v) => s.copyWith(split: v),
  ),
  SpecParam(
    'zm',
    'zoom',
    'Zoom',
    'Magnifies the whole face.',
    0.5,
    2,
    2,
    '×',
    'Lens',
    (s) => s.zoom,
    (s, v) => s.copyWith(zoom: v),
  ),
  SpecParam(
    'bu',
    'bulge',
    'Bulge',
    'Swells the middle like a droplet.',
    -0.5,
    1,
    2,
    '',
    'Lens',
    (s) => s.bulge,
    (s, v) => s.copyWith(bulge: v),
  ),
  SpecParam(
    'dm',
    'dome',
    'Dome',
    'How sharply the bulge curves.',
    0.5,
    6,
    1,
    '',
    'Lens',
    (s) => s.dome,
    (s, v) => s.copyWith(dome: v),
  ),
  SpecParam(
    'tw',
    'twistRadians',
    'Twist',
    'Turns the picture in the glass.',
    -1.5,
    1.5,
    2,
    ' rad',
    'Lens',
    (s) => s.twistRadians,
    (s, v) => s.copyWith(twistRadians: v),
  ),
  SpecParam(
    'tn',
    'tint',
    'Darken or lighten',
    'Below zero darkens the body, above lightens it.',
    -1,
    1,
    2,
    '',
    'Body',
    (s) => s.tint,
    (s, v) => s.copyWith(tint: v),
  ),
  SpecParam(
    'ct',
    'contrast',
    'Contrast',
    'Of the picture behind the glass.',
    0.5,
    1.8,
    2,
    '×',
    'Body',
    (s) => s.contrast,
    (s, v) => s.copyWith(contrast: v),
  ),
  SpecParam(
    'gr',
    'grainOpacity',
    'Grain',
    'Fine noise against colour bands.',
    0,
    0.08,
    3,
    '',
    'Body',
    (s) => s.grainOpacity,
    (s, v) => s.copyWith(grainOpacity: v),
  ),
  SpecParam(
    'wh',
    'waveHeight',
    'Wave height',
    'Ripples on the face. Waving glass does not merge.',
    0,
    40,
    0,
    ' px',
    'Waves',
    (s) => s.waveHeight,
    (s, v) => s.copyWith(waveHeight: v),
  ),
  SpecParam(
    'wz',
    'waveSize',
    'Wave length',
    'From one crest to the next.',
    40,
    600,
    0,
    ' px',
    'Waves',
    (s) => s.waveSize,
    (s, v) => s.copyWith(waveSize: v),
  ),
  SpecParam(
    'ws',
    'waveSpeed',
    'Wave speed',
    'How fast the crests travel.',
    0,
    4,
    1,
    '×',
    'Waves',
    (s) => s.waveSpeed,
    (s, v) => s.copyWith(waveSpeed: v),
  ),
  SpecParam(
    'la',
    'lightAngleDegrees',
    'Light angle',
    'Clockwise from above. Or drag the sun.',
    0,
    360,
    0,
    '°',
    'Light',
    (s) => s.lightAngleDegrees,
    (s, v) => s.copyWith(lightAngleDegrees: v),
  ),
  SpecParam(
    'ls',
    'lightSpread',
    'Light spread',
    'From a tight spot to all around the rim.',
    0,
    1,
    2,
    '',
    'Light',
    (s) => s.lightSpread,
    (s, v) => s.copyWith(lightSpread: v),
  ),
  SpecParam(
    'lf',
    'lightFar',
    'Far side',
    'Light that comes out opposite.',
    0,
    1.5,
    2,
    '',
    'Light',
    (s) => s.lightFar,
    (s, v) => s.copyWith(lightFar: v),
  ),
  SpecParam(
    'rs',
    'rimStrength',
    'Rim light',
    'Brightness of the edge line.',
    0,
    2,
    2,
    '',
    'Rim',
    (s) => s.rimStrength,
    (s, v) => s.copyWith(rimStrength: v),
  ),
  SpecParam(
    'rw',
    'rimWidth',
    'Rim width',
    'Width of the edge line.',
    0,
    4,
    1,
    ' px',
    'Rim',
    (s) => s.rimWidth,
    (s, v) => s.copyWith(rimWidth: v),
  ),
  SpecParam(
    'gl',
    'gloss',
    'Gloss',
    'A broad shine on the bevel.',
    0,
    1,
    2,
    '',
    'Rim',
    (s) => s.gloss,
    (s, v) => s.copyWith(gloss: v),
  ),
  SpecParam(
    'id',
    'innerDark',
    'Inner shade',
    'Darkens the bevel away from light.',
    0,
    1,
    2,
    '',
    'Rim',
    (s) => s.innerDark,
    (s, v) => s.copyWith(innerDark: v),
  ),
  SpecParam(
    'so',
    'shadowOpacity',
    'Shadow',
    'How dark the shadow is.',
    0,
    1,
    2,
    '',
    'Shadow',
    (s) => s.shadowOpacity,
    (s, v) => s.copyWith(shadowOpacity: v),
  ),
  SpecParam(
    'ss',
    'shadowSize',
    'Shadow size',
    'How far it spreads.',
    0,
    240,
    0,
    ' px',
    'Shadow',
    (s) => s.shadowSize,
    (s, v) => s.copyWith(shadowSize: v),
  ),
  SpecParam(
    'sy',
    'shadowOffsetY',
    'Shadow drop',
    'How far below the glass.',
    -40,
    160,
    0,
    ' px',
    'Shadow',
    (s) => s.shadowOffsetY,
    (s, v) => s.copyWith(shadowOffsetY: v),
  ),
  SpecParam(
    'ce',
    'cornerExponent',
    'Superellipse',
    '2 is a circular arc, 5 a smooth squircle.',
    2,
    10,
    1,
    '',
    'Corners',
    (s) => s.cornerExponent,
    (s, v) => s.copyWith(cornerExponent: v),
  ),
];

SpecParam specParam(String name) =>
    specParams.firstWhere((SpecParam p) => p.name == name);

/// The kinds of looks.
enum PresetGroup {
  everyday('Everyday'),
  lens('Lens'),
  colour('Colour'),
  effects('Effects');

  const PresetGroup(this.label);

  final String label;
}

/// A named look, with the scene that shows it best.
@immutable
class Preset {
  const Preset(
    this.id,
    this.name,
    this.spec, {
    required this.group,
    required this.note,
    this.radius = 48,
    this.tint = 0,
    this.pieces = StudioState.startPieces,
    this.spacing = 32,
    this.wallpaper = 'mesh',
    this.subject = StudioSubject.shapes,
  });

  final String id;
  final String name;
  final PresetGroup group;

  /// What it is like, in two to four words.
  final String note;
  final GlassOpticalSpec spec;
  final double radius;

  /// ARGB of the colour in the glass, 0 for none.
  final int tint;

  /// The glasses of its scene, and how far they reach for each other.
  final List<Piece> pieces;
  final double spacing;

  /// The background of its scene, and what stands on it.
  final String wallpaper;
  final StudioSubject subject;
}

// Clear glass with a bright rim, which the other looks start from.
final GlassOpticalSpec _clear = AppleThemeData.dark().glass.copyWith(
  blurSigma: 1.2,
  rimBlurSigma: 0.2,
  edgeWidth: 70,
  edgeBend: 150,
  bulge: 0.12,
  tint: -0.04,
  rimStrength: 1.4,
  shadowOpacity: 0.45,
);

// A coloured glass: a little soft, so the colour is what is seen.
final GlassOpticalSpec _dyed = _clear.copyWith(
  blurSigma: 3,
  rimBlurSigma: 0.6,
  tint: 0,
  gloss: 0.3,
);

const List<Piece> _one = <Piece>[Piece(0, 0, 360, 230)];
const List<Piece> _round = <Piece>[Piece(0, 0, 270, 270)];

/// The looks of the studio, by group. The first is what it starts with.
final List<Preset> presets = <Preset>[
  Preset(
    'clear',
    'Clear',
    _clear,
    group: PresetGroup.everyday,
    note: 'Crisp, bright rim',
    radius: 64,
  ),
  Preset(
    'regular',
    'Regular',
    GlassOpticalSpec.iosRegular.copyWith(blurSigma: 14, tint: -0.18),
    group: PresetGroup.everyday,
    note: 'The system material',
    radius: 56,
    pieces: _one,
    wallpaper: 'type',
  ),
  Preset(
    'frost',
    'Frost',
    GlassOpticalSpec.frosted.copyWith(tint: 0.16, grainOpacity: 0.04),
    group: PresetGroup.everyday,
    note: 'Deep, soft blur',
    radius: 44,
    pieces: _one,
  ),
  Preset(
    'milk',
    'Milk',
    GlassOpticalSpec.iosRegular.copyWith(blurSigma: 20, tint: 0.68, prism: 0.1),
    group: PresetGroup.everyday,
    note: 'Bright, opaque white',
    radius: 56,
    pieces: _one,
  ),
  Preset(
    'smoke',
    'Smoke',
    _clear.copyWith(
      tint: -0.72,
      blurSigma: 7,
      rimBlurSigma: 1.5,
      rimStrength: 1.1,
      shadowOpacity: 0.6,
    ),
    group: PresetGroup.everyday,
    note: 'Dark and readable',
    radius: 32,
    pieces: _one,
  ),
  Preset(
    'droplet',
    'Droplet',
    GlassOpticalSpec.droplet.copyWith(
      blurSigma: 0.6,
      rimBlurSigma: 0.2,
      zoom: 1.15,
      bulge: 0.9,
      rimStrength: 1.6,
      gloss: 0.6,
    ),
    group: PresetGroup.lens,
    note: 'Round, fat lens',
    radius: 260,
    pieces: <Piece>[Piece(-60, 0, 260, 260), Piece(150, 50, 120, 120)],
    spacing: 44,
    wallpaper: 'type',
  ),
  Preset(
    'magnifier',
    'Magnifier',
    _clear.copyWith(
      zoom: 1.75,
      bulge: 0.12,
      blurSigma: 0,
      rimBlurSigma: 0,
      edgeWidth: 30,
      edgeBend: 44,
      tint: 0,
      prism: 0.15,
      rimStrength: 1.9,
      shadowOpacity: 0.7,
    ),
    group: PresetGroup.lens,
    note: 'Zooms into type',
    radius: 260,
    pieces: _round,
    wallpaper: 'type',
  ),
  Preset(
    'deep',
    'Deep lens',
    GlassOpticalSpec.resWebDefault.copyWith(
      blurSigma: 2,
      rimBlurSigma: 0.4,
      edgeWidth: 130,
      edgeBend: 200,
      tint: -0.32,
    ),
    group: PresetGroup.lens,
    note: 'Wide bending bevel',
    radius: 96,
    pieces: _one,
    wallpaper: 'type',
  ),
  Preset(
    'concave',
    'Concave',
    _clear.copyWith(
      bulge: -0.5,
      zoom: 0.66,
      blurSigma: 0,
      rimBlurSigma: 0,
      edgeWidth: 20,
      edgeBend: 30,
    ),
    group: PresetGroup.lens,
    note: 'Shrinks the view',
    radius: 260,
    pieces: _round,
    wallpaper: 'type',
  ),
  Preset(
    'honey',
    'Honey',
    _dyed,
    group: PresetGroup.colour,
    note: 'Warm amber',
    tint: 0x8CF59E0B,
    radius: 84,
    wallpaper: 'type',
  ),
  Preset(
    'ocean',
    'Ocean',
    _dyed.copyWith(waveHeight: 7, waveSize: 220, waveSpeed: 0.7),
    group: PresetGroup.colour,
    note: 'Cool, soft swell',
    tint: 0x800EA5E9,
    radius: 72,
    pieces: _one,
  ),
  Preset(
    'rose',
    'Rose',
    _dyed.copyWith(blurSigma: 16, rimBlurSigma: 4, edgeBend: 60),
    group: PresetGroup.colour,
    note: 'Frosted pink',
    tint: 0x80F43F5E,
    radius: 260,
    pieces: <Piece>[Piece(0, 0, 420, 170)],
    wallpaper: 'type',
  ),
  Preset(
    'mint',
    'Mint',
    _dyed.copyWith(blurSigma: 0.8, edgeWidth: 40, edgeBend: 60, gloss: 0.6),
    group: PresetGroup.colour,
    note: 'Clear green pane',
    tint: 0x7310B981,
    radius: 24,
    pieces: _one,
  ),
  Preset(
    'grape',
    'Grape',
    _dyed.copyWith(bulge: 0.6, dome: 3, tint: -0.25),
    group: PresetGroup.colour,
    note: 'Rich violet drops',
    tint: 0xA68B5CF6,
    radius: 260,
    pieces: <Piece>[
      Piece(-110, 10, 190, 190),
      Piece(80, -30, 160, 160),
      Piece(190, 80, 100, 100),
    ],
    spacing: 56,
  ),
  Preset(
    'prism',
    'Prism',
    _clear.copyWith(
      prism: 1,
      split: 1,
      edgeWidth: 130,
      edgeBend: 200,
      blurSigma: 0,
      rimBlurSigma: 0,
      tint: 0,
      rimStrength: 1.6,
    ),
    group: PresetGroup.effects,
    note: 'Splits the colours',
    radius: 100,
    pieces: _one,
    wallpaper: 'type',
  ),
  Preset(
    'ripple',
    'Ripple',
    _clear.copyWith(waveHeight: 26, waveSize: 130, blurSigma: 0.4, tint: -0.06),
    group: PresetGroup.effects,
    note: 'Moving water',
    radius: 80,
    pieces: _one,
    wallpaper: 'type',
  ),
  Preset(
    'vortex',
    'Vortex',
    _clear.copyWith(twistRadians: 1.4, bulge: 0.35, blurSigma: 0.4),
    group: PresetGroup.effects,
    note: 'Twisted picture',
    radius: 260,
    pieces: _round,
    wallpaper: 'type',
  ),
  Preset(
    'fluid',
    'Fluid',
    _clear.copyWith(bulge: 0.3, edgeWidth: 60, gloss: 0.5),
    group: PresetGroup.effects,
    note: 'Drops that merge',
    radius: 260,
    pieces: <Piece>[
      Piece(-140, -10, 170, 170),
      Piece(20, 20, 130, 130),
      Piece(150, -20, 150, 150),
      Piece(40, -110, 80, 80),
    ],
    spacing: 90,
  ),
];

/// Ids of looks of earlier links, and what is closest to them now.
const Map<String, String> oldPresetIds = <String, String>{
  'ios': 'regular',
  'loupe': 'magnifier',
};

Preset presetOf(String id) {
  final String now = oldPresetIds[id] ?? id;
  return presets.firstWhere(
    (Preset p) => p.id == now,
    orElse: () => presets.first,
  );
}

/// One glass: where its middle is from the middle of the stage, and how big it is.
@immutable
class Piece {
  const Piece(this.x, this.y, this.width, this.height);

  static const double minSide = 48;
  static const double maxSide = 520;
  static const double far = 900;

  final double x;
  final double y;
  final double width;
  final double height;

  Piece copyWith({double? x, double? y, double? width, double? height}) =>
      Piece(
        (x ?? this.x).clamp(-far, far).roundToDouble(),
        (y ?? this.y).clamp(-far, far).roundToDouble(),
        (width ?? this.width).clamp(minSide, maxSide).roundToDouble(),
        (height ?? this.height).clamp(minSide, maxSide).roundToDouble(),
      );

  static Piece lerp(Piece a, Piece b, double t) => Piece(
    a.x + (b.x - a.x) * t,
    a.y + (b.y - a.y) * t,
    a.width + (b.width - a.width) * t,
    a.height + (b.height - a.height) * t,
  );

  @override
  bool operator ==(Object other) =>
      other is Piece &&
      other.x == x &&
      other.y == y &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(x, y, width, height);
}

/// Everything that a link to the studio holds.
@immutable
class StudioState {
  const StudioState({
    required this.preset,
    required this.spec,
    required this.radius,
    required this.tint,
    required this.pieces,
    required this.spacing,
    required this.wallpaper,
    required this.speed,
    required this.playing,
    required this.wipe,
    required this.loupe,
    this.subject = StudioSubject.shapes,
  });

  /// As the studio opens.
  factory StudioState.initial([Preset? preset]) {
    final Preset p = preset ?? presets.first;
    return StudioState(
      preset: p.id,
      spec: p.spec,
      radius: p.radius,
      tint: p.tint,
      pieces: p.pieces,
      spacing: p.spacing,
      wallpaper: p.wallpaper,
      subject: p.subject,
      speed: 1,
      playing: true,
      wipe: null,
      loupe: false,
    );
  }

  static const List<Piece> startPieces = <Piece>[
    Piece(-70, -5, 310, 210),
    Piece(192, 40, 150, 150),
  ];

  /// Where a further glass appears.
  static const List<Piece> spare = <Piece>[
    Piece(-80, 0, 320, 220),
    Piece(190, 30, 140, 140),
    Piece(-250, -130, 110, 110),
    Piece(120, -150, 180, 90),
  ];

  static const List<double> speeds = <double>[0.5, 1, 2];
  static const double maxSpacing = 120;
  static const double maxRadius = 260;

  /// The look it was last taken from.
  final String preset;
  final GlassOpticalSpec spec;
  final double radius;

  /// ARGB of the colour in the glass, 0 for none.
  final int tint;
  final List<Piece> pieces;

  /// `GlassMerge.spacing`.
  final double spacing;
  final String wallpaper;
  final double speed;
  final bool playing;

  /// Where the line between plain blur and Liquid Glass is, from 0 to 1.
  final double? wipe;
  final bool loupe;
  final StudioSubject subject;

  /// The corners of a piece of UI: rounder than this cuts into what it holds.
  double get subjectRadius => radius < 56 ? radius : 56;

  /// Whether the glasses flow into one: waving glass is drawn on its own.
  bool get merges => pieces.length > 1 && spec.waveHeight <= 0;

  static const Object _keep = Object();

  StudioState copyWith({
    String? preset,
    GlassOpticalSpec? spec,
    double? radius,
    int? tint,
    List<Piece>? pieces,
    double? spacing,
    String? wallpaper,
    double? speed,
    bool? playing,
    Object? wipe = _keep,
    bool? loupe,
    StudioSubject? subject,
  }) => StudioState(
    preset: preset ?? this.preset,
    spec: spec ?? this.spec,
    radius: radius ?? this.radius,
    tint: tint ?? this.tint,
    pieces: pieces ?? this.pieces,
    spacing: spacing ?? this.spacing,
    wallpaper: wallpaper ?? this.wallpaper,
    speed: speed ?? this.speed,
    playing: playing ?? this.playing,
    wipe: identical(wipe, _keep) ? this.wipe : wipe as double?,
    loupe: loupe ?? this.loupe,
    subject: subject ?? this.subject,
  );

  StudioState withPiece(int i, Piece p) =>
      copyWith(pieces: <Piece>[...pieces]..[i] = p);

  StudioState withCount(int n) => copyWith(
    pieces: <Piece>[
      for (int i = 0; i < n.clamp(1, spare.length); i++)
        i < pieces.length ? pieces[i] : spare[i],
    ],
  );

  /// The scene of [p]. A subject that was chosen by hand stays, so that looks can be
  /// compared on it.
  StudioState withPreset(Preset p) => copyWith(
    preset: p.id,
    spec: p.spec,
    radius: p.radius,
    tint: p.tint,
    pieces: p.pieces,
    spacing: p.spacing,
    wallpaper: p.wallpaper,
    subject: subject == presetOf(preset).subject ? p.subject : subject,
  );

  @override
  bool operator ==(Object other) =>
      other is StudioState &&
      other.preset == preset &&
      other.spec == spec &&
      other.radius == radius &&
      other.tint == tint &&
      listEquals(other.pieces, pieces) &&
      other.spacing == spacing &&
      other.wallpaper == wallpaper &&
      other.speed == speed &&
      other.playing == playing &&
      other.wipe == wipe &&
      other.loupe == loupe &&
      other.subject == subject;

  @override
  int get hashCode => Object.hash(
    subject,
    preset,
    spec,
    radius,
    tint,
    Object.hashAll(pieces),
    spacing,
    wallpaper,
    speed,
    playing,
    wipe,
    loupe,
  );

  /// The part of an address after `?`: only what differs from the chosen look.
  Map<String, String> toQuery() {
    final Preset base = presetOf(preset);
    final StudioState start = StudioState.initial(base);
    return <String, String>{
      if (base.id != presets.first.id) 'look': base.id,
      for (final SpecParam p in specParams)
        if (!p.same(p.get(spec), p.get(base.spec)))
          p.key: number(p.get(spec), p.digits),
      if (radius != start.radius) 'r': number(radius, 0),
      if (tint != start.tint) 'c': tint.toRadixString(16).padLeft(8, '0'),
      if (!listEquals(pieces, start.pieces))
        'g': pieces
            .map(
              (Piece p) => <double>[
                p.x,
                p.y,
                p.width,
                p.height,
              ].map((double v) => number(v, 0)).join('.'),
            )
            .join('_'),
      if (spacing != start.spacing) 'm': number(spacing, 0),
      if (wallpaper != start.wallpaper) 'bg': wallpaper,
      if (subject != start.subject) 'on': subject.name,
      if (speed != start.speed) 'v': number(speed),
      if (!playing) 'still': '1',
      if (wipe != null) 'wipe': number(wipe!),
      if (loupe) 'zoom': '1',
    };
  }

  /// `/playground`, with a query if anything was changed.
  String get address {
    final Map<String, String> query = toQuery();
    return query.isEmpty
        ? '/playground'
        : '/playground?${query.entries.map((e) => '${e.key}=${e.value}').join('&')}';
  }

  /// What [query] says. Whatever is unknown or wrong in it is left as it is at the start, and
  /// numbers are kept in their ranges.
  static StudioState fromQuery(Map<String, String> query) {
    final Preset base = presetOf(query['look'] ?? '');
    StudioState state = StudioState.initial(base);
    double? read(String? text, double min, double max) {
      final double? v = text == null ? null : double.tryParse(text);
      return v == null || !v.isFinite ? null : v.clamp(min, max);
    }

    GlassOpticalSpec spec = state.spec;
    for (final SpecParam p in specParams) {
      final double? v = read(query[p.key], p.min, p.max);
      if (v != null) spec = p.put(spec, p.round(v));
    }
    final String c = query['c'] ?? '';
    final List<Piece> pieces = <Piece>[];
    for (final String part in (query['g'] ?? '').split('_')) {
      final List<String> n = part.split('.');
      if (n.length != 4 || pieces.length == spare.length) continue;
      final double? x = read(n[0], -Piece.far, Piece.far);
      final double? y = read(n[1], -Piece.far, Piece.far);
      final double? w = read(n[2], Piece.minSide, Piece.maxSide);
      final double? h = read(n[3], Piece.minSide, Piece.maxSide);
      if (x == null || y == null || w == null || h == null) continue;
      pieces.add(Piece(x, y, w, h).copyWith());
    }
    final String bg = query['bg'] ?? '';
    return state.copyWith(
      spec: spec,
      radius: read(query['r'], 0, maxRadius)?.roundToDouble(),
      tint: RegExp(r'^[0-9a-fA-F]{8}$').hasMatch(c)
          ? int.parse(c, radix: 16)
          : c == '0'
          ? 0
          : null,
      pieces: pieces.isEmpty ? null : pieces,
      spacing: read(query['m'], 0, maxSpacing)?.roundToDouble(),
      wallpaper: wallpapers.any((Wallpaper w) => w.id == bg) ? bg : null,
      speed: read(query['v'], 0.25, 2),
      playing: query['still'] == '1' ? false : null,
      wipe: read(query['wipe'], 0, 1),
      loupe: query['zoom'] == '1' ? true : null,
      subject: StudioSubject.values.asNameMap()[query['on']],
    );
  }

  /// The Dart code of the glass as it is now: only what differs from the defaults.
  String get code {
    const String pad = '  ';
    final List<String> values = <String>[
      for (final SpecParam p in specParams)
        if (p.name != 'cornerExponent' && !p.same(p.get(spec), p.initial))
          '${p.name}: ${number(p.get(spec), p.digits)},',
    ];
    String specCode(String indent) => values.isEmpty
        ? 'const GlassOpticalSpec()'
        : 'const GlassOpticalSpec(\n'
              '${values.map((String v) => '$indent$pad$v').join('\n')}\n'
              '$indent)';
    final SpecParam exponent = specParam('cornerExponent');
    List<String> surface(Piece p, String? look) => <String>[
      ?look,
      if (radius != 38) 'borderRadius: ${number(radius, 0)},',
      if (!exponent.same(spec.cornerExponent, exponent.initial))
        'cornerExponent: ${number(spec.cornerExponent, 1)},',
      if (tint != 0)
        'tint: const Color(0x${tint.toRadixString(16).padLeft(8, '0').toUpperCase()}),',
      'child: const SizedBox(width: ${number(p.width, 0)}, height: ${number(p.height, 0)}),',
    ];
    String call(String name, List<String> lines, String indent) =>
        '$name(\n${lines.map((String l) => '$indent$pad$l').join('\n')}\n$indent)';

    if (subject != StudioSubject.shapes) {
      // A piece of UI: the look goes to the theme, and everything made of the kit takes it.
      return call('AppleTheme', <String>[
        'data: AppleThemeData.dark().copyWith(\n'
            '$pad${pad}glass: ${specCode('$pad$pad')},\n'
            '$pad),',
        'child: ${call('GlassSurface', <String>[if (subjectRadius != 38) 'borderRadius: ${number(subjectRadius, 0)},', if (tint != 0) 'tint: const Color(0x${tint.toRadixString(16).padLeft(8, '0').toUpperCase()}),', 'padding: const EdgeInsets.all(20),', "child: const Text('Your content'),"], pad)},',
      ], '');
    }
    if (pieces.length == 1) {
      return call(
        'GlassSurface',
        surface(pieces.first, 'spec: ${specCode(pad)},'),
        '',
      );
    }
    double left = double.infinity;
    double top = double.infinity;
    double right = -double.infinity;
    double bottom = -double.infinity;
    for (final Piece p in pieces) {
      left = p.x - p.width / 2 < left ? p.x - p.width / 2 : left;
      top = p.y - p.height / 2 < top ? p.y - p.height / 2 : top;
      right = p.x + p.width / 2 > right ? p.x + p.width / 2 : right;
      bottom = p.y + p.height / 2 > bottom ? p.y + p.height / 2 : bottom;
    }
    // Merged glass takes its look from the GlassMerge, waving glass from each surface.
    final String indent = pad * 4;
    final List<String> children = <String>[
      for (final Piece p in pieces)
        '${indent}Positioned(\n'
            '$indent${pad}left: ${number(p.x - p.width / 2 - left, 0)},\n'
            '$indent${pad}top: ${number(p.y - p.height / 2 - top, 0)},\n'
            '$indent${pad}child: ${call('GlassSurface', surface(p, merges ? null : 'spec: ${specCode('$indent$pad$pad')},'), '$indent$pad')},\n'
            '$indent),',
    ];
    final String stack =
        'SizedBox(\n'
        '    width: ${number(right - left, 0)},\n'
        '    height: ${number(bottom - top, 0)},\n'
        '    child: Stack(\n'
        '      children: [\n'
        '${children.join('\n')}\n'
        '      ],\n'
        '    ),\n'
        '  )';
    if (!merges) return stack.replaceAll('\n  ', '\n');
    return call('GlassMerge', <String>[
      if (spacing != 20) 'spacing: ${number(spacing, 0)},',
      'spec: ${specCode(pad)},',
      'child: $stack,',
    ], '');
  }
}
