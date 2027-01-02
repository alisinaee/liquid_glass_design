/// Live stages of motion and light: glass that turns in space, and neon that lights it.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controls/controls.dart';
import 'common.dart';
import 'sway.dart';

// Tilt

/// The named tilt with these values, if there is one.
(GlassTilt, String?) _tiltOf(Values v) {
  final double degrees = v.number('angle').roundToDouble();
  final double glare = v.number('glare'),
      lift = v.number('lift'),
      damping = v.number('damping');
  for (final (String name, GlassTilt t) in const <(String, GlassTilt)>[
    ('card', GlassTilt.card),
    ('subtle', GlassTilt.subtle),
    ('button', GlassTilt.button),
  ]) {
    if ((t.maxAngle * 180 / math.pi - degrees).abs() < 0.5 &&
        (t.glare - glare).abs() < 0.005 &&
        (t.lift - lift).abs() < 0.0005 &&
        (t.dampingRatio - damping).abs() < 0.005) {
      return (t, name);
    }
  }
  return (
    GlassTilt(
      maxAngle: degrees * math.pi / 180,
      glare: glare,
      lift: lift,
      dampingRatio: damping,
    ),
    null,
  );
}

String _tiltCode(Values v) {
  final (GlassTilt t, String? name) = _tiltOf(v);
  final String tilt = name != null
      ? 'GlassTilt.$name'
      : 'const GlassTilt(\n    maxAngle: ${n(t.maxAngle, 3)},\n    glare: ${n(t.glare, 2)},\n'
            '    lift: ${n(t.lift, 3)},\n    dampingRatio: ${n(t.dampingRatio, 2)},\n  )';
  final String title = "const Text('Aurora')";
  final double depth = v.number('depth').roundToDouble();
  return dartCall('GlassCard', <(String, String?)>[
    ('tilt', v.flag('on') ? tilt : null),
    (
      'child',
      depth == 0 || !v.flag('on')
          ? title
          : 'const GlassDepth(z: ${n(depth)}, child: Text(\'Aurora\'))',
    ),
  ]);
}

Widget _tiltStage(BuildContext context, Values v, SetValue set) => Sway(
  builder: (BuildContext context, ValueListenable<Offset> lean) =>
      _tiltParts(context, v, lean),
);

/// The card of the page, turned towards a corner and held there, for its picture.
Widget tiltPicture(BuildContext context) => MediaQuery(
  // A still picture asks for no motion, and that would lay the glass flat.
  data: MediaQuery.of(context).copyWith(disableAnimations: false),
  child: Center(
    heightFactor: 1.5,
    child: _tiltCard(
      context,
      GlassTilt.card.copyWith(
        maxAngle: 20 * math.pi / 180,
        glare: 0.7,
        device: const AlwaysStoppedAnimation<Offset>(Offset(1, -1)),
      ),
      44,
    ),
  ),
);

Widget _tiltCard(BuildContext context, GlassTilt? tilt, double z) => GlassCard(
  tilt: tilt,
  padding: const EdgeInsets.all(20),
  child: SizedBox(
    width: 250,
    height: 124,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GlassDepth(
          z: z,
          child: say(context, 'Aurora', size: 28, weight: FontWeight.w700),
        ),
        GlassDepth(
          z: z * 0.55,
          child: say(context, 'Layers at three heights', size: 14),
        ),
        const Spacer(),
        Align(
          alignment: Alignment.bottomRight,
          child: GlassDepth(
            z: z * 0.8,
            child: Icon(
              Icons.contactless_rounded,
              size: 30,
              color: inkOf(context),
            ),
          ),
        ),
      ],
    ),
  ),
);

Widget _tiltParts(
  BuildContext context,
  Values v,
  ValueListenable<Offset> lean,
) {
  final bool on = v.flag('on');
  final GlassTilt? tilt = on
      ? tiltOf(context, _tiltOf(v).$1.copyWith(device: lean))
      : null;
  final GlassTilt? small = on ? tiltOf(context, GlassTilt.button) : null;
  final double z = v.number('depth');
  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 18,
      children: <Widget>[
        _tiltCard(context, tilt, z),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 14,
          children: <Widget>[
            GlassButton(
              tilt: small,
              variant: GlassButtonVariant.icon,
              shape: GlassButtonShape.circle,
              controlSize: GlassControlSize.extraLarge,
              semanticsLabel: 'Favourite',
              onPressed: () {},
              child: const Icon(Icons.favorite_rounded),
            ),
            GlassSurface(
              tilt: tilt,
              borderRadius: 28,
              child: SizedBox(
                width: 210,
                height: 56,
                child: Center(child: say(context, 'A wide bar turns less')),
              ),
            ),
          ],
        ),
        pane(
          context,
          say(context, 'Move the pointer, or drag a finger', size: 13),
        ),
      ],
    ),
  );
}

const ComponentSpec tiltSpec = ComponentSpec(
  size: Size(320, 320),
  wallpaper: 'orbits',
  calm: true,
  build: _tiltStage,
  code: _tiltCode,
  controls: <Control<Object>>[
    NumberControl(
      'angle',
      'Largest angle',
      initial: 12,
      min: 0,
      max: 20,
      unit: '°',
    ),
    NumberControl('glare', 'Glare', initial: 0.5, min: 0, max: 1, digits: 2),
    NumberControl('lift', 'Lift', initial: 0.035, min: 0, max: 0.08, digits: 3),
    NumberControl(
      'damping',
      'Damping',
      initial: 0.55,
      min: 0.3,
      max: 1,
      digits: 2,
    ),
    NumberControl('depth', 'Depth', initial: 32, min: 0, max: 48, unit: ' px'),
    FlagControl('on', 'Tilt', initial: true),
  ],
  variants: <Variant>[
    Variant('Card', <String, Object>{}),
    Variant('Quiet', <String, Object>{
      'angle': 7.0,
      'glare': 0.3,
      'lift': 0.015,
      'damping': 0.75,
    }),
    Variant('Lively', <String, Object>{
      'angle': 15.0,
      'glare': 0.6,
      'lift': 0.06,
      'damping': 0.48,
    }),
    Variant('Flat', <String, Object>{'on': false}),
  ],
);

// Neon

const int _pink = 0xFFFF2D95;

const Map<int, String> _neonColours = <int, String>{
  0: 'Pink',
  0xFF00E5FF: 'Cyan',
  0xFFFFB020: 'Amber',
  0xFF30D158: 'Green',
};

Path _wave(Size size) {
  final double mid = size.height / 2, w = size.width / 4;
  final Path path = Path()..moveTo(0, mid);
  for (int i = 0; i < 4; i++) {
    path.quadraticBezierTo(
      w * (i + 0.5),
      i.isEven ? 0 : size.height,
      w * (i + 1),
      mid,
    );
  }
  return path;
}

String _neonCode(Values v) {
  final Color? picked = v.colour('color');
  final String? colour = picked == null ? null : 'const ${dartColour(picked)}';
  final double intensity = v.number('intensity'), reach = v.number('reach');
  final List<(String, String?)> shared = <(String, String?)>[
    ('color', colour),
    ('intensity', intensity > 0.995 ? null : n(intensity, 2)),
    ('on', v.flag('on') ? null : 'false'),
    ('reach', reach.round() == 200 ? null : n(reach)),
  ];
  final String light = switch (v.choice('source')) {
    'text' => dartCall('NeonText', <(String, String?)>[
      ('', "'Open'"),
      ...shared,
    ]),
    'path' => dartCall('NeonPath', <(String, String?)>[
      ('size', 'const Size(160, 24)'),
      (
        'path',
        '(size) => Path()\n    ..moveTo(0, size.height / 2)\n'
            '    ..lineTo(size.width, size.height / 2)',
      ),
      ...shared,
    ]),
    'glow' => dartCall('GlassGlow', <(String, String?)>[
      ('color', colour ?? 'const ${dartColour(const Color(_pink))}'),
      (
        'intensity',
        !v.flag('on')
            ? '0'
            : intensity > 0.995
            ? null
            : n(intensity, 2),
      ),
      ('radius', reach.round() == 200 ? null : n(reach)),
      ('child', 'const SizedBox.square(dimension: 24)'),
    ]),
    _ => dartCall('NeonIcon', <(String, String?)>[
      ('', 'Icons.favorite'),
      ...shared,
    ]),
  };
  return dartCall('GlassGlowScope', <(String, String?)>[
    (
      'child',
      'Column(\n  mainAxisSize: MainAxisSize.min,\n  children: [\n'
          '    ${light.replaceAll('\n', '\n    ')},\n'
          '    const SizedBox(height: 16),\n'
          "    const GlassCard(child: Text('Lit by neon')),\n"
          '  ],\n)',
    ),
  ]);
}

Widget _neon(BuildContext context, Values v, SetValue set) {
  const Size box = Size(320, 280);
  final Color colour = v.colour('color') ?? const Color(_pink);
  final double intensity = v.number('intensity'), reach = v.number('reach');
  final bool on = v.flag('on');
  final double turn = v.number('angle') * math.pi / 180;
  final Offset centre = box.center(Offset.zero);
  final Offset at = centre + Offset(math.cos(turn) * 112, math.sin(turn) * 100);
  final Widget light = switch (v.choice('source')) {
    'text' => NeonText(
      'Open',
      color: colour,
      intensity: intensity,
      reach: reach,
      on: on,
      style: const TextStyle(fontSize: 30),
    ),
    'path' => NeonPath(
      size: const Size(84, 22),
      path: _wave,
      color: colour,
      intensity: intensity,
      reach: reach,
      on: on,
    ),
    'glow' => GlassGlow(
      color: colour,
      intensity: on ? intensity : 0,
      radius: reach,
      // Light with no tube: a ring says where the hand holds it.
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: inkOf(context), width: 2),
        ),
      ),
    ),
    _ => NeonIcon(
      Icons.favorite,
      size: 46,
      color: colour,
      intensity: intensity,
      reach: reach,
      on: on,
    ),
  };
  return Center(
    child: GlassGlowScope(
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Drag the light round the glass',
        child: Grab(
          onMove: (Offset p, Offset by) {
            final Offset from = p - centre;
            set('angle', (math.atan2(from.dy, from.dx) * 180 / math.pi) % 360);
          },
          child: SizedBox.fromSize(
            size: box,
            child: Stack(
              children: <Widget>[
                Center(
                  child: GlassSurface(
                    borderRadius: 32,
                    child: SizedBox(
                      width: 150,
                      height: 110,
                      child: Center(child: say(context, 'Drag the light')),
                    ),
                  ),
                ),
                Positioned(
                  left: at.dx,
                  top: at.dy,
                  child: FractionalTranslation(
                    translation: const Offset(-0.5, -0.5),
                    child: light,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

const ComponentSpec neonSpec = ComponentSpec(
  size: Size(320, 280),
  wallpaper: 'ribbon',
  calm: true,
  night: true,
  build: _neon,
  code: _neonCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'source',
      'Light',
      initial: 'icon',
      options: <String, String>{
        'text': 'Text',
        'icon': 'Icon',
        'path': 'Path',
        'glow': 'Glow',
      },
    ),
    ColourControl('color', 'Colour', options: _neonColours),
    NumberControl(
      'intensity',
      'Intensity',
      initial: 1,
      min: 0.2,
      max: 1,
      digits: 2,
    ),
    NumberControl(
      'reach',
      'Reach',
      initial: 200,
      min: 60,
      max: 300,
      unit: ' px',
    ),
    NumberControl('angle', 'Place', initial: 250, min: 0, max: 360, unit: '°'),
    FlagControl('on', 'Switched on', initial: true),
  ],
  variants: <Variant>[
    Variant('Heart', <String, Object>{}),
    Variant('Sign', <String, Object>{
      'source': 'text',
      'color': 0xFF00E5FF,
      'angle': 270.0,
    }),
    Variant('Wave', <String, Object>{
      'source': 'path',
      'color': 0xFFFFB020,
      'angle': 90.0,
    }),
    Variant('Lamp', <String, Object>{'source': 'glow', 'color': 0xFF30D158}),
    Variant('Off', <String, Object>{'on': false}),
  ],
);
