import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controls/controls.dart';

String _code(Values v) {
  final Color? tint = v.colour('tint');
  final bool union = v.flag('union');
  final int count = v.number('count').round();
  final double gap = v.number('gap');
  final String piece = dartCall('GlassSurface', <(String, String?)>[
    ('glassId', 'i'),
    ('glassUnion', union ? "'tools'" : null),
    ('child', 'Icon(icons[i])'),
  ]);
  return dartCall('GlassMerge', <(String, String?)>[
    ('spacing', v.number('spacing').round().toString()),
    ('tint', tint == null ? null : 'const ${dartColour(tint)}'),
    (
      'child',
      dartCall('Row', <(String, String?)>[
        ('spacing', gap.round().toString()),
        (
          'children',
          '[\n  for (var i = 0; i < $count; i++)\n    ${piece.replaceAll('\n', '\n    ')},\n]',
        ),
      ]),
    ),
  ]);
}

const List<(IconData, String)> _tools = <(IconData, String)>[
  (Icons.photo_rounded, 'Photo'),
  (Icons.mic_rounded, 'Audio'),
  (Icons.videocam_rounded, 'Video'),
  (Icons.draw_rounded, 'Draw'),
  (Icons.place_rounded, 'Place'),
];

Widget _build(BuildContext context, Values v, SetValue set) {
  final int count = v.number('count').round();
  final double gap = v.number('gap');
  final Color? tint = v.colour('tint');
  final Color ink = AppleTheme.of(context).colors.label;
  const double side = 56;
  final double row = count * side + (count - 1) * gap;
  Widget drop(IconData icon, String name, {bool pull = false}) => GlassSurface(
    glassId: name,
    glassUnion: v.flag('union') && !pull ? 'tools' : null,
    draggable: pull,
    interactive: pull,
    semanticsLabel: pull ? 'Drop to pull into the others' : name,
    borderRadius: side / 2,
    cornerExponent: 2,
    child: SizedBox.square(
      dimension: side,
      child: Icon(icon, color: ink, size: 24),
    ),
  );
  return GlassMerge(
    spacing: v.number('spacing'),
    tint: tint,
    spec: AppleTheme.of(context).glass.copyWith(blurSigma: 4, rimBlurSigma: 1),
    child: Stack(
      children: <Widget>[
        for (int i = 0; i < count; i++)
          Positioned(
            left: 180 - row / 2 + i * (side + gap),
            top: 118,
            child: drop(_tools[i].$1, _tools[i].$2),
          ),
        Positioned(
          left: 180 - side / 2,
          top: 26,
          child: drop(Icons.open_with_rounded, 'Pull me', pull: true),
        ),
      ],
    ),
  );
}

const ComponentSpec mergeSpec = ComponentSpec(
  size: Size(360, 200),
  wallpaper: 'mercury',
  build: _build,
  code: _code,
  controls: <Control<Object>>[
    NumberControl(
      'spacing',
      'Spacing',
      initial: 28,
      min: 0,
      max: 60,
      unit: ' px',
    ),
    NumberControl(
      'gap',
      'Gap between drops',
      initial: 20,
      min: 0,
      max: 48,
      unit: ' px',
    ),
    CountControl('count', 'Drops', initial: 3, min: 2, max: 5),
    FlagControl('union', 'One union'),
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
    Variant('Apart', <String, Object>{'spacing': 8.0}),
    Variant('Flowing', <String, Object>{'spacing': 40.0, 'gap': 12.0}),
    Variant('Union', <String, Object>{'union': true, 'gap': 24.0}),
    Variant('Tinted', <String, Object>{'tint': 0x99007AFF}),
  ],
);
