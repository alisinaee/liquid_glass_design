/// Live stages of the material: surface, looks, tint, corners and the layer group.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controls/controls.dart';
import 'common.dart';

// Surface

String _surfaceCode(Values v) {
  final Color? tint = v.colour('tint');
  return dartCall('GlassSurface', <(String, String?)>[
    ('borderRadius', n(v.number('radius'))),
    ('padding', 'const EdgeInsets.all(${n(v.number('padding'))})'),
    ('tint', tint == null ? null : 'const ${dartColour(tint)}'),
    ('draggable', unless(v.flag('draggable'), false, 'true')),
    ('interactive', unless(v.flag('interactive'), false, 'true')),
    ('child', "const Text('21° in Lisbon')"),
  ]);
}

Widget _surface(BuildContext context, Values v, SetValue set) => Center(
  child: GlassSurface(
    borderRadius: v.number('radius'),
    padding: EdgeInsets.all(v.number('padding')),
    tint: v.colour('tint'),
    draggable: v.flag('draggable'),
    interactive: v.flag('interactive'),
    semanticsLabel: 'Weather in Lisbon',
    child: SizedBox(
      width: 232,
      height: 108,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          say(context, 'Lisbon', size: 15),
          Row(
            children: <Widget>[
              say(context, '21°', size: 48, weight: FontWeight.w300),
              const Spacer(),
              const Icon(Icons.wb_twilight_rounded, size: 40),
            ],
          ),
          say(context, 'Clear evening, light wind', size: 13, dim: 0.85),
        ],
      ),
    ),
  ),
);

const ComponentSpec surfaceSpec = ComponentSpec(
  size: Size(320, 190),
  wallpaper: 'ribbon',
  build: _surface,
  code: _surfaceCode,
  controls: <Control<Object>>[
    NumberControl(
      'radius',
      'Corner radius',
      initial: 36,
      min: 8,
      max: 72,
      unit: ' px',
    ),
    NumberControl(
      'padding',
      'Padding',
      initial: 20,
      min: 8,
      max: 32,
      unit: ' px',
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
    FlagControl('draggable', 'Can be pulled', initial: true),
    FlagControl('interactive', 'Reacts to the pointer'),
  ],
  variants: <Variant>[
    Variant('Card', <String, Object>{}),
    Variant('Capsule', <String, Object>{'radius': 72.0}),
    Variant('Square', <String, Object>{'radius': 12.0, 'padding': 16.0}),
    Variant('Tinted', <String, Object>{'tint': 0x99007AFF}),
  ],
);

// Looks

const Map<String, (String, GlassOpticalSpec)> _looks =
    <String, (String, GlassOpticalSpec)>{
      'iosRegular': ('Regular', GlassOpticalSpec.iosRegular),
      'iosClear': ('Clear', GlassOpticalSpec.iosClear),
      'frosted': ('Frosted', GlassOpticalSpec.frosted),
      'droplet': ('Droplet', GlassOpticalSpec.droplet),
    };

String _variantsCode(Values v) {
  final String look = v.choice('look');
  final double shade = v.number('shade');
  final bool shaded = n(shade, 2) != '0.00' && n(shade, 2) != '-0.00';
  return dartCall('GlassSurface', <(String, String?)>[
    (
      'spec',
      'GlassOpticalSpec.$look${shaded ? '.copyWith(tint: ${n(shade, 2)})' : ''}',
    ),
    ('borderRadius', n(v.number('radius'))),
    ('draggable', unless(v.flag('draggable'), false, 'true')),
    ('child', "const Text('${_looks[look]!.$1}')"),
  ]);
}

Widget _variants(BuildContext context, Values v, SetValue set) {
  final (String name, GlassOpticalSpec spec) = _looks[v.choice('look')]!;
  return Center(
    child: GlassSurface(
      spec: spec.copyWith(tint: v.number('shade')),
      borderRadius: v.number('radius'),
      draggable: v.flag('draggable'),
      interactive: v.flag('draggable'),
      semanticsLabel: '$name glass',
      child: SizedBox(
        width: 260,
        height: 144,
        child: Center(
          child: say(context, name, size: 24, weight: FontWeight.w700),
        ),
      ),
    ),
  );
}

const ComponentSpec variantsSpec = ComponentSpec(
  size: Size(310, 180),
  wallpaper: 'arcs',
  build: _variants,
  code: _variantsCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'look',
      'Variant',
      initial: 'iosRegular',
      options: <String, String>{
        'iosRegular': 'Regular',
        'iosClear': 'Clear',
        'frosted': 'Frosted',
        'droplet': 'Droplet',
      },
    ),
    NumberControl(
      'shade',
      'Darker or lighter',
      initial: 0,
      min: -0.8,
      max: 0.8,
      digits: 2,
    ),
    NumberControl(
      'radius',
      'Corner radius',
      initial: 44,
      min: 8,
      max: 72,
      unit: ' px',
    ),
    FlagControl('draggable', 'Can be pulled', initial: true),
  ],
  variants: <Variant>[
    Variant('Regular', <String, Object>{}),
    Variant('Clear', <String, Object>{'look': 'iosClear'}),
    Variant('Frosted', <String, Object>{'look': 'frosted'}),
    Variant('Droplet', <String, Object>{'look': 'droplet', 'radius': 72.0}),
  ],
);

// Tint

String _tintCode(Values v) {
  final Color colour = v.colour('colour')!;
  return dartCall('GlassSurface', <(String, String?)>[
    (
      'tint',
      'const ${dartColour(colour)}.withValues(alpha: ${n(v.number('strength'), 2)})',
    ),
    ('borderRadius', n(v.number('radius'))),
    ('draggable', unless(v.flag('draggable'), false, 'true')),
    ('child', "const Text('Focus until 18:00')"),
  ]);
}

Widget _tint(BuildContext context, Values v, SetValue set) => Center(
  child: GlassSurface(
    tint: v.colour('colour')!.withValues(alpha: v.number('strength')),
    borderRadius: v.number('radius'),
    draggable: v.flag('draggable'),
    interactive: v.flag('draggable'),
    semanticsLabel: 'Tinted glass',
    // No colour is named: the text turns white or black by the tint.
    child: const SizedBox(
      width: 270,
      height: 120,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.do_not_disturb_on_rounded, size: 40),
          SizedBox(width: 14),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Focus',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              Text('Until 18:00', style: TextStyle(fontSize: 15)),
            ],
          ),
        ],
      ),
    ),
  ),
);

const ComponentSpec tintSpec = ComponentSpec(
  size: Size(310, 170),
  wallpaper: 'mercury',
  build: _tint,
  code: _tintCode,
  controls: <Control<Object>>[
    ColourControl(
      'colour',
      'Colour',
      initial: 0xFF0066D6,
      options: <int, String>{
        0xFF0066D6: 'Blue',
        0xFF17803D: 'Green',
        0xFFB94311: 'Orange',
        0xFFB51E50: 'Pink',
        0xFF6B30B0: 'Violet',
      },
    ),
    NumberControl(
      'strength',
      'Strength',
      initial: 0.75,
      min: 0.5,
      max: 1,
      digits: 2,
    ),
    NumberControl(
      'radius',
      'Corner radius',
      initial: 40,
      min: 12,
      max: 60,
      unit: ' px',
    ),
    FlagControl('draggable', 'Can be pulled', initial: true),
  ],
  variants: <Variant>[
    Variant('Blue', <String, Object>{}),
    Variant('Pink, light', <String, Object>{
      'colour': 0xFFB51E50,
      'strength': 0.55,
    }),
    Variant('Green, full', <String, Object>{
      'colour': 0xFF17803D,
      'strength': 1.0,
    }),
    Variant('Violet capsule', <String, Object>{
      'colour': 0xFF6B30B0,
      'radius': 60.0,
    }),
  ],
);

// Corners

String _cornersCode(Values v) {
  final double width = v.number('side');
  final Color fill = v.colour('fill')!;
  return dartCall('Container', <(String, String?)>[
    ('width', '240'),
    ('height', '160'),
    (
      'decoration',
      'const ${dartCall('ShapeDecoration', <(String, String?)>[
        ('color', dartColour(fill)),
        ('shape', dartCall('SuperellipseBorder', <(String, String?)>[('radius', n(v.number('radius'))), ('cornerExponent', n(v.number('exponent'), 1)), ('side', n(width, 1) == '0.0' ? null : 'BorderSide(color: Color(0xFFFFFFFF), width: ${n(width, 1)})')])),
      ])}',
    ),
  ]);
}

Widget _corners(BuildContext context, Values v, SetValue set) {
  final double width = v.number('side');
  final double radius = v.number('radius');
  return Center(
    child: Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Container(
          width: 240,
          height: 160,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: v.colour('fill'),
            shape: SuperellipseBorder(
              radius: radius,
              cornerExponent: v.number('exponent'),
              side: width < 0.05
                  ? BorderSide.none
                  : BorderSide(color: Colors.white, width: width),
            ),
          ),
          child: Text(
            'n = ${n(v.number('exponent'), 1)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        // A plain rounded corner of the same radius, to compare with.
        if (v.flag('compare'))
          IgnorePointer(
            child: Container(
              width: 240,
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: const Color(0xFFFFD60A), width: 1.5),
              ),
            ),
          ),
      ],
    ),
  );
}

const ComponentSpec cornersSpec = ComponentSpec(
  size: Size(300, 180),
  wallpaper: 'grid',
  build: _corners,
  code: _cornersCode,
  controls: <Control<Object>>[
    NumberControl(
      'radius',
      'Corner radius',
      initial: 56,
      min: 0,
      max: 80,
      unit: ' px',
    ),
    NumberControl(
      'exponent',
      'Corner exponent',
      initial: 5,
      min: 2,
      max: 8,
      digits: 1,
    ),
    NumberControl(
      'side',
      'Outline',
      initial: 2,
      min: 0,
      max: 6,
      digits: 1,
      unit: ' px',
    ),
    ColourControl(
      'fill',
      'Fill',
      initial: 0xE60066D6,
      options: <int, String>{
        0xE60066D6: 'Blue',
        0xE617803D: 'Green',
        0xE6B51E50: 'Pink',
        0xE62A2A33: 'Graphite',
      },
    ),
    FlagControl('compare', 'Compare with a circle arc', initial: true),
  ],
  variants: <Variant>[
    Variant('Continuous', <String, Object>{}),
    Variant('Circle arc', <String, Object>{'exponent': 2.0}),
    Variant('Squarer', <String, Object>{'exponent': 8.0, 'radius': 80.0}),
    Variant('Slight', <String, Object>{'radius': 20.0, 'side': 0.0}),
  ],
);

// Layer group

String _groupCode(Values v) {
  final double gap = v.number('gap');
  final int spin = v.number('spin').round();
  final String row = dartCall('Row', <(String, String?)>[
    ('mainAxisSize', 'MainAxisSize.min'),
    ('spacing', unless(n(gap), '0', n(gap))),
    (
      'children',
      "const [\n  GlassSurface(child: Text('Back')),\n  GlassSurface(draggable: true, child: Text('Play')),\n  GlassSurface(child: Text('Next')),\n]",
    ),
  ]);
  if (!v.flag('grouped')) return row;
  final String group = dartCall('GlassLayerGroup', <(String, String?)>[
    ('light', 'light'),
    ('shareBackdrop', unless(v.flag('share'), true, 'false')),
    ('child', row),
  ]);
  return '// Keep the light in a State.\n'
      'final light = GlassLight(angleDegrees: ${n(v.number('angle'))}'
      '${spin == 0 ? '' : ', spin: $spin'});\n\n'
      'return $group;';
}

class _Group extends StatefulWidget {
  const _Group(this.v);

  final Values v;

  @override
  State<_Group> createState() => _GroupState();
}

class _GroupState extends State<_Group> {
  GlassLight? _light;

  GlassLight _lightOf(Values v) {
    final double angle = v.number('angle');
    final double spin = v.number('spin').roundToDouble();
    final GlassLight? now = _light;
    if (now != null && now.angleDegrees == angle && now.spin == spin) {
      return now;
    }
    return _light = GlassLight(angleDegrees: angle, spin: spin);
  }

  @override
  Widget build(BuildContext context) {
    final Values v = widget.v;
    final bool grouped = v.flag('grouped');
    // Deep shadows, so that it shows on whom they fall.
    final GlassOpticalSpec spec = AppleTheme.of(context).glass.copyWith(
      shadowOpacity: 0.8,
      shadowSize: 90,
      shadowOffsetY: 10,
      rimStrength: 2.4,
      rimWidth: 2,
    );
    Widget piece(IconData icon, String name, {bool pull = false}) {
      final Widget glass = GlassSurface(
        spec: grouped
            ? spec
            : spec.copyWith(lightAngleDegrees: v.number('angle')),
        draggable: pull,
        interactive: pull,
        borderRadius: 28,
        semanticsLabel: pull ? '$name, can be pulled' : name,
        child: SizedBox(
          width: 88,
          height: 88,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 30),
              say(context, name, size: 12),
            ],
          ),
        ),
      );
      // Alone, each piece is its own group.
      return grouped ? glass : GlassLayerGroup(child: glass);
    }

    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: v.number('gap'),
      children: <Widget>[
        piece(Icons.skip_previous_rounded, 'Back'),
        piece(Icons.play_arrow_rounded, 'Play', pull: true),
        piece(Icons.skip_next_rounded, 'Next'),
      ],
    );
    return Center(
      child: grouped
          ? GlassLayerGroup(
              light: _lightOf(v),
              shareBackdrop: v.flag('share'),
              child: row,
            )
          : row,
    );
  }
}

Widget _group(BuildContext context, Values v, SetValue set) => _Group(v);

const ComponentSpec layerGroupSpec = ComponentSpec(
  size: Size(330, 160),
  wallpaper: 'orbits',
  build: _group,
  code: _groupCode,
  controls: <Control<Object>>[
    FlagControl('grouped', 'In one group', initial: true),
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
      'Light goes round',
      initial: 0,
      min: 0,
      max: 90,
      unit: '°/s',
    ),
    NumberControl('gap', 'Gap', initial: 10, min: 0, max: 24, unit: ' px'),
    FlagControl('share', 'Share one copy of the screen', initial: true),
  ],
  variants: <Variant>[
    Variant('Grouped', <String, Object>{}),
    Variant('On their own', <String, Object>{'grouped': false}),
    Variant('Moving light', <String, Object>{'spin': 45.0}),
    Variant('Touching', <String, Object>{'gap': 0.0}),
  ],
);
