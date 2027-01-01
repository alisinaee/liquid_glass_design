/// What the studio shows, as plain data: the look, the glasses and the scene, their way into
/// an address and back, and the Dart code of them.
library;

import 'package:flutter/foundation.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';

/// Which tab of the inspector a value belongs to.
enum StudioTab { optics, shape, light, presets }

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
    this.tab,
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
  final StudioTab tab;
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

const StudioTab _o = StudioTab.optics;
const StudioTab _l = StudioTab.light;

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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _o,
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
    _l,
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
    _l,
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
    _l,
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
    _l,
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
    _l,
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
    _l,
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
    _l,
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
    _l,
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
    _l,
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
    _l,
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
    StudioTab.shape,
    'Corners',
    (s) => s.cornerExponent,
    (s, v) => s.copyWith(cornerExponent: v),
  ),
];

SpecParam specParam(String name) =>
    specParams.firstWhere((SpecParam p) => p.name == name);

/// A named look.
@immutable
class Preset {
  const Preset(
    this.id,
    this.name,
    this.spec, {
    this.radius = 48,
    this.tint = 0,
  });

  final String id;
  final String name;
  final GlassOpticalSpec spec;
  final double radius;

  /// ARGB of the colour in the glass, 0 for none.
  final int tint;
}

// The glass of the kit's dark theme: clear, bright at the rim.
final GlassOpticalSpec _clear = AppleThemeData.dark().glass.copyWith(
  tint: -0.08,
);

/// The looks of the studio. The first is what it starts with.
final List<Preset> presets = <Preset>[
  Preset('clear', 'Clear', _clear),
  const Preset('frost', 'Frost', GlassOpticalSpec.frosted, radius: 40),
  const Preset('droplet', 'Droplet', GlassOpticalSpec.droplet, radius: 160),
  Preset(
    'prism',
    'Prism',
    _clear.copyWith(
      prism: 1,
      split: 1,
      edgeWidth: 90,
      edgeBend: 170,
      blurSigma: 0.6,
      tint: -0.05,
    ),
    radius: 60,
  ),
  Preset(
    'loupe',
    'Loupe',
    _clear.copyWith(
      zoom: 1.5,
      bulge: 0.35,
      blurSigma: 0,
      rimBlurSigma: 0,
      edgeWidth: 40,
      edgeBend: 70,
      tint: 0,
      rimStrength: 1.8,
    ),
    radius: 160,
  ),
  Preset(
    'ripple',
    'Ripple',
    _clear.copyWith(waveHeight: 14, waveSize: 160, blurSigma: 1, tint: -0.1),
    radius: 64,
  ),
  Preset(
    'vortex',
    'Vortex',
    _clear.copyWith(twistRadians: 0.9, bulge: 0.3, blurSigma: 1),
    radius: 160,
  ),
  const Preset('ios', 'iOS regular', GlassOpticalSpec.iosRegular),
  Preset(
    'milk',
    'Milk',
    GlassOpticalSpec.iosRegular.copyWith(tint: 0.55, prism: 0.1),
    radius: 56,
  ),
  Preset(
    'smoke',
    'Smoke',
    _clear.copyWith(
      tint: -0.72,
      blurSigma: 14,
      rimBlurSigma: 3,
      rimStrength: 0.9,
      shadowOpacity: 0.6,
    ),
    radius: 32,
  ),
  const Preset('deep', 'Deep lens', GlassOpticalSpec.resWebDefault, radius: 72),
];

Preset presetOf(String id) =>
    presets.firstWhere((Preset p) => p.id == id, orElse: () => presets.first);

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
  });

  /// As the studio opens.
  factory StudioState.initial([Preset? preset]) {
    final Preset p = preset ?? presets.first;
    return StudioState(
      preset: p.id,
      spec: p.spec,
      radius: p.radius,
      tint: p.tint,
      pieces: startPieces,
      spacing: 32,
      wallpaper: 'arcs',
      speed: 1,
      playing: true,
      wipe: null,
      loupe: false,
    );
  }

  static const List<Piece> startPieces = <Piece>[
    Piece(-80, 0, 320, 220),
    Piece(190, 30, 140, 140),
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
  );

  StudioState withPiece(int i, Piece p) =>
      copyWith(pieces: <Piece>[...pieces]..[i] = p);

  StudioState withCount(int n) => copyWith(
    pieces: <Piece>[
      for (int i = 0; i < n.clamp(1, spare.length); i++)
        i < pieces.length ? pieces[i] : spare[i],
    ],
  );

  /// The look of [p], with the glasses and the scene as they are.
  StudioState withPreset(Preset p) =>
      copyWith(preset: p.id, spec: p.spec, radius: p.radius, tint: p.tint);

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
      other.loupe == loupe;

  @override
  int get hashCode => Object.hash(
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
