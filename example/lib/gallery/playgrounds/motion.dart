/// Live stages where the effect is the thing to play with: morphing, springs, light and the
/// scene.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';
import '../backgrounds/player.dart';
import '../controls/controls.dart';
import 'common.dart';

// Morphing

const List<(IconData, String, String)> _tools = <(IconData, String, String)>[
  (Icons.photo_rounded, 'Photo', 'photo'),
  (Icons.mic_rounded, 'Audio', 'mic'),
  (Icons.videocam_rounded, 'Video', 'videocam'),
  (Icons.place_rounded, 'Place', 'place'),
];

String _morphCode(Values v) {
  final String way = v.choice('way');
  final Color? tint = v.colour('tint');
  final int count = v.number('count').round();
  final String tools = <String>[
    for (final (_, _, String name) in _tools.take(count))
      dartCall('const GlassSurface', <(String, String?)>[
        ('glassId', "'$name'"),
        (
          'glassTransition',
          unless(way, 'matchedGeometry', 'GlassTransition.$way'),
        ),
        ('child', 'Icon(Icons.$name)'),
      ], indent: '      '),
  ].join(',\n      ');
  return dartCall('GlassMerge', <(String, String?)>[
    ('spacing', n(v.number('spacing'))),
    ('tint', colourCode(tint)),
    (
      'child',
      dartCall('Row', <(String, String?)>[
        ('mainAxisSize', 'MainAxisSize.min'),
        ('spacing', '12'),
        (
          'children',
          '[\n  if (open) ...[\n      $tools,\n  ],\n  GlassSurface(\n    glassId: \'toggle\',\n    onPressed: () => setState(() => open = !open),\n    child: const Icon(Icons.add),\n  ),\n]',
        ),
      ]),
    ),
  ]);
}

Widget _morph(BuildContext context, Values v, SetValue set) {
  final bool open = v.flag('open');
  final int count = v.number('count').round();
  final GlassTransition way = GlassTransition.values.byName(v.choice('way'));
  // Where the tools go, around the button in the middle.
  const List<Offset> places = <Offset>[
    Offset(-92, 0),
    Offset(92, 0),
    Offset(-46, -80),
    Offset(46, -80),
  ];
  Widget drop(
    IconData icon,
    String name, {
    required Object id,
    double side = 68,
    VoidCallback? onPressed,
  }) => GlassSurface(
    glassId: id,
    glassTransition: way,
    onPressed: onPressed ?? () {},
    semanticsLabel: name,
    borderRadius: side / 2,
    cornerExponent: 2,
    child: SizedBox.square(
      dimension: side,
      child: Icon(icon, size: 28, color: inkOf(context)),
    ),
  );
  return GlassMerge(
    spacing: v.number('spacing'),
    tint: v.colour('tint'),
    spec: AppleTheme.of(context).glass.copyWith(blurSigma: 3, rimBlurSigma: 1),
    child: Stack(
      children: <Widget>[
        if (open)
          for (int i = 0; i < count; i++)
            Positioned(
              left: 160 + places[i].dx - 34,
              top: 134 + places[i].dy - 34,
              child: drop(_tools[i].$1, _tools[i].$2, id: _tools[i].$3),
            ),
        Positioned(
          left: 160 - 40,
          top: 134 - 40,
          child: drop(
            open ? Icons.close_rounded : Icons.add_rounded,
            open ? 'Close the tools' : 'Show the tools',
            id: 'toggle',
            side: 80,
            onPressed: () => set('open', !open),
          ),
        ),
      ],
    ),
  );
}

const ComponentSpec morphSpec = ComponentSpec(
  size: Size(320, 190),
  wallpaper: 'mercury',
  build: _morph,
  code: _morphCode,
  controls: <Control<Object>>[
    FlagControl('open', 'Open', initial: true),
    CountControl('count', 'Tools', initial: 3, min: 1, max: 4),
    NumberControl(
      'spacing',
      'Spacing',
      initial: 28,
      min: 0,
      max: 60,
      unit: ' px',
    ),
    ChoiceControl(
      'way',
      'Comes and goes',
      initial: 'matchedGeometry',
      options: <String, String>{
        'matchedGeometry': 'Morph',
        'materialize': 'Fade in',
        'identity': 'At once',
      },
    ),
    ColourControl(
      'tint',
      'Tint',
      options: <int, String>{
        0: 'None',
        0x99007AFF: 'Blue',
        0x991E9E48: 'Green',
        0x99E0245E: 'Pink',
      },
    ),
  ],
  variants: <Variant>[
    Variant('Open', <String, Object>{}),
    Variant('Closed', <String, Object>{'open': false}),
    Variant('Four, flowing', <String, Object>{'count': 4.0, 'spacing': 48.0}),
    Variant('Materialize', <String, Object>{'way': 'materialize'}),
  ],
);

// Springs

String _springsCode(Values v) {
  final double speed = v.number('velocity');
  return '''
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: ${n(speed, 1)},
    dampingRatio: ${n(v.number('damping'), 2)},
    frequency: ${n(v.number('frequency'), 1)},
  ),
);''';
}

class _Spring extends StatefulWidget {
  const _Spring(this.v);

  final Values v;

  @override
  State<_Spring> createState() => _SpringState();
}

/// A puck on two springs: throw it and it swings back, tap and it goes there.
class _SpringState extends State<_Spring> with SingleTickerProviderStateMixin {
  static const Size _room = Size(340, 220);

  // Made at the start: made in dispose, it would look up a tree that is gone.
  late final Ticker _ticker;
  GlassSpring? _x;
  GlassSpring? _y;

  /// From the middle of the stage.
  final ValueNotifier<Offset> _at = ValueNotifier<Offset>(Offset.zero);
  Offset _home = Offset.zero;

  void _tick(Duration now) {
    final double t = now.inMicroseconds / 1e6;
    _at.value = Offset(_x!.x(t), _y!.x(t));
    if (_x!.isDone(t) && _y!.isDone(t)) {
      _at.value = _home;
      _ticker.stop();
    }
  }

  void _go(Offset to, Offset velocity) {
    _home = to;
    _ticker.stop();
    if (MediaQuery.disableAnimationsOf(context)) {
      _at.value = to;
      return;
    }
    GlassSpring spring(double from, double end, double speed) => GlassSpring(
      start: from,
      end: end,
      velocity: speed,
      dampingRatio: widget.v.number('damping'),
      frequency: widget.v.number('frequency'),
      positionTolerance: 0.2,
      velocityTolerance: 2,
    );
    _x = spring(_at.value.dx, to.dx, velocity.dx);
    _y = spring(_at.value.dy, to.dy, velocity.dy);
    _ticker.start();
  }

  Offset _clamp(Offset o) => Offset(
    o.dx.clamp(-_room.width / 2 + 60, _room.width / 2 - 60),
    o.dy.clamp(-_room.height / 2 + 60, _room.height / 2 - 60),
  );

  /// Throws it from the middle with the speed of the control.
  void _throw() {
    _at.value = const Offset(-104, 0);
    _go(Offset.zero, Offset(widget.v.number('velocity') * 220, 0));
  }

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  @override
  void didUpdateWidget(_Spring old) {
    super.didUpdateWidget(old);
    // A new spring shows what it does at once.
    for (final String id in <String>['damping', 'frequency', 'velocity']) {
      if (old.v.number(id) != widget.v.number(id)) {
        _throw();
        return;
      }
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox.fromSize(
      size: _room,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Semantics(
              button: true,
              label: 'Tap to send the glass there',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (TapUpDetails d) => _go(
                  _clamp(d.localPosition - _room.center(Offset.zero)),
                  Offset.zero,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Center(
              child: pane(
                context,
                say(context, 'Throw it, or tap anywhere', size: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<Offset>(
            valueListenable: _at,
            builder: (BuildContext context, Offset at, Widget? puck) =>
                Positioned(
                  left: _room.width / 2 + at.dx - 60,
                  top: _room.height / 2 + at.dy - 60,
                  child: puck!,
                ),
            child: Grab(
              onMove: (_, Offset by) {
                _ticker.stop();
                _at.value = _clamp(_at.value + by);
              },
              onEnd: (Offset velocity) => _go(Offset.zero, velocity / 2),
              child: GlassSurface(
                spec: GlassOpticalSpec.iosClear,
                borderRadius: 60,
                cornerExponent: 2,
                onPressed: _throw,
                semanticsLabel: 'Glass on a spring',
                child: SizedBox.square(
                  dimension: 120,
                  child: Icon(
                    Icons.open_with_rounded,
                    size: 30,
                    color: inkOf(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _springs(BuildContext context, Values v, SetValue set) => _Spring(v);

const ComponentSpec springsSpec = ComponentSpec(
  size: Size(340, 220),
  wallpaper: 'grid',
  build: _springs,
  code: _springsCode,
  controls: <Control<Object>>[
    NumberControl(
      'damping',
      'Damping ratio',
      initial: 0.55,
      min: 0.15,
      max: 1.5,
      digits: 2,
    ),
    NumberControl(
      'frequency',
      'Frequency',
      initial: 1.8,
      min: 0.6,
      max: 4,
      digits: 1,
      unit: ' Hz',
    ),
    NumberControl(
      'velocity',
      'Starting speed',
      initial: 2,
      min: 0,
      max: 6,
      digits: 1,
    ),
  ],
  variants: <Variant>[
    Variant('Lively', <String, Object>{}),
    Variant('Bouncy', <String, Object>{'damping': 0.25}),
    Variant('Critical', <String, Object>{'damping': 1.0}),
    Variant('Slow', <String, Object>{'damping': 0.8, 'frequency': 0.8}),
  ],
);

// Light

String _lightCode(Values v) {
  final int spin = v.number('spin').round();
  final String group = dartCall('GlassLayerGroup', <(String, String?)>[
    ('light', 'light'),
    ('child', "const GlassSurface(child: Text('Lit glass'))"),
  ]);
  return '// Keep the light in a State.\n'
      'final light = GlassLight(angleDegrees: ${n(v.number('angle'))}'
      '${spin == 0 ? '' : ', spin: $spin'});\n\n'
      'return $group;';
}

class _Light extends StatefulWidget {
  const _Light(this.v, this.set);

  final Values v;
  final SetValue set;

  @override
  State<_Light> createState() => _LightState();
}

class _LightState extends State<_Light> {
  static const Size _room = Size(340, 220);
  GlassLight? _light;

  GlassLight _lightNow() {
    final double angle = widget.v.number('angle');
    final double spin = widget.v.number('spin').roundToDouble();
    final GlassLight? now = _light;
    if (now != null && now.angleDegrees == angle && now.spin == spin) {
      return now;
    }
    return _light = GlassLight(angleDegrees: angle, spin: spin);
  }

  // The lamp is where the finger is: its angle from the middle, clockwise from above.
  void _point(Offset at) {
    final Offset from = at - _room.center(Offset.zero);
    widget.set('angle', (math.atan2(from.dx, -from.dy) * 180 / math.pi) % 360);
  }

  @override
  Widget build(BuildContext context) {
    final double angle = widget.v.number('angle');
    final double rad = angle * math.pi / 180;
    final Offset lamp =
        _room.center(Offset.zero) +
        Offset(math.sin(rad) * 142, -math.cos(rad) * 86);
    final GlassOpticalSpec spec = AppleTheme.of(context).glass.copyWith(
      rimStrength: widget.v.number('rim'),
      rimWidth: 3,
      gloss: 0.9,
      lightSpread: 0.65,
      lightFar: 0.1,
    );
    Widget drop(double side, IconData icon) => GlassSurface(
      spec: spec,
      borderRadius: side / 2,
      cornerExponent: 2,
      child: SizedBox.square(
        dimension: side,
        child: Icon(icon, size: side * 0.34, color: inkOf(context)),
      ),
    );
    return Center(
      child: SizedBox.fromSize(
        size: _room,
        child: Semantics(
          label: 'Drag around to move the light',
          child: Grab(
            onMove: (Offset at, _) => _point(at),
            child: Stack(
              children: <Widget>[
                Center(
                  child: GlassLayerGroup(
                    light: _lightNow(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 14,
                      children: <Widget>[
                        drop(76, Icons.nightlight_round),
                        drop(112, Icons.lightbulb_rounded),
                        drop(76, Icons.flare_rounded),
                      ],
                    ),
                  ),
                ),
                if (widget.v.number('spin') < 0.5)
                  Positioned(
                    left: lamp.dx - 18,
                    top: lamp.dy - 18,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFFFE9A8),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Color(0x99FFD45A),
                            blurRadius: 24,
                            spreadRadius: 6,
                          ),
                        ],
                      ),
                      child: SizedBox.square(
                        dimension: 36,
                        child: Icon(
                          Icons.open_with_rounded,
                          size: 18,
                          color: Color(0xFF3A2A00),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _lightStage(BuildContext context, Values v, SetValue set) =>
    _Light(v, set);

const ComponentSpec lightSpec = ComponentSpec(
  size: Size(340, 220),
  wallpaper: 'ribbon',
  build: _lightStage,
  code: _lightCode,
  controls: <Control<Object>>[
    NumberControl(
      'angle',
      'Light from',
      initial: 325,
      min: 0,
      max: 360,
      unit: '°',
    ),
    NumberControl(
      'spin',
      'Goes round',
      initial: 0,
      min: 0,
      max: 90,
      unit: '°/s',
    ),
    NumberControl(
      'rim',
      'Rim strength on stage',
      initial: 3,
      min: 0.5,
      max: 4,
      digits: 1,
    ),
  ],
  variants: <Variant>[
    Variant('Upper left', <String, Object>{}),
    Variant('From the right', <String, Object>{'angle': 90.0}),
    Variant('From below', <String, Object>{'angle': 180.0}),
    Variant('Going round', <String, Object>{'spin': 45.0}),
  ],
);

// Scene

String _sceneCode(Values v) => dartCall('GlassScene', <(String, String?)>[
  (
    'background',
    "Image.asset('assets/${v.choice('picture')}.webp', fit: BoxFit.cover)",
  ),
  (
    'child',
    dartCall('Center', <(String, String?)>[
      (
        'child',
        dartCall('GlassSurface', <(String, String?)>[
          ('spec', 'GlassOpticalSpec.${v.choice('look')}'),
          ('borderRadius', n(v.number('radius'))),
          ('draggable', 'true'),
          ('child', "const Text('Hello')"),
        ]),
      ),
    ]),
  ),
]);

Widget _scene(BuildContext context, Values v, SetValue set) => Center(
  child: ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: SizedBox(
      width: 320,
      height: 200,
      child: GlassScene(
        background: MovingWallpaper(
          wallpaper: wallpaperOf(v.choice('picture')),
        ),
        child: Center(
          child: GlassSurface(
            spec: switch (v.choice('look')) {
              'iosRegular' => GlassOpticalSpec.iosRegular,
              'droplet' => GlassOpticalSpec.droplet,
              _ => GlassOpticalSpec.iosClear,
            },
            draggable: true,
            interactive: true,
            borderRadius: v.number('radius'),
            semanticsLabel: 'Glass over the scene',
            child: const SizedBox(
              width: 168,
              height: 100,
              child: Center(
                child: Text(
                  'Drag me',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    shadows: <Shadow>[Shadow(blurRadius: 8)],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

const ComponentSpec sceneSpec = ComponentSpec(
  size: Size(330, 210),
  wallpaper: 'mercury',
  build: _scene,
  code: _sceneCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'picture',
      'Background of the scene',
      initial: 'arcs',
      options: <String, String>{
        'arcs': 'Arcs',
        'orbits': 'Orbits',
        'ribbon': 'Ribbon',
      },
    ),
    ChoiceControl(
      'look',
      'Look',
      initial: 'iosClear',
      options: <String, String>{
        'iosClear': 'Clear',
        'iosRegular': 'Regular',
        'droplet': 'Droplet',
      },
    ),
    NumberControl(
      'radius',
      'Corner radius',
      initial: 40,
      min: 8,
      max: 50,
      unit: ' px',
    ),
  ],
  variants: <Variant>[
    Variant('Clear', <String, Object>{}),
    Variant('Droplet', <String, Object>{'look': 'droplet', 'radius': 50.0}),
    Variant('Regular', <String, Object>{
      'look': 'iosRegular',
      'picture': 'orbits',
    }),
  ],
);
