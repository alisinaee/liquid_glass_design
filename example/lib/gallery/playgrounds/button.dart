import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controls/controls.dart';
import 'common.dart';

const Map<String, IconData> _icons = <String, IconData>{
  'play': Icons.play_arrow_rounded,
  'add': Icons.add_rounded,
  'share': Icons.ios_share_rounded,
  // An icon button has one whatever is said.
  'text': Icons.play_arrow_rounded,
};

const Map<String, String> _labels = <String, String>{
  'play': 'Play album',
  'add': 'New note',
  'share': 'Share',
  'text': 'Play album',
};

String _code(Values v) {
  final String variant = v.choice('variant');
  final String icon = v.choice('icon');
  final String glyph = switch (icon) {
    'add' => 'Icons.add',
    'share' => 'Icons.ios_share',
    _ => 'Icons.play_arrow',
  };
  final bool iconOnly = variant == 'icon';
  final Color? accent = v.colour('accent');
  final double radius = v.number('radius');
  final String child = iconOnly
      ? 'const Icon($glyph)'
      : icon != 'text'
      ? "const Row(\n  mainAxisSize: MainAxisSize.min,\n  children: [Icon($glyph), SizedBox(width: 8), Text('${_labels[icon]}')],\n)"
      : "const Text('${_labels[icon]}')";
  return dartCall('GlassButton', <(String, String?)>[
    ('variant', variant == 'regular' ? null : 'GlassButtonVariant.$variant'),
    (
      'controlSize',
      unless(
        v.choice('size'),
        'regular',
        'GlassControlSize.${v.choice('size')}',
      ),
    ),
    (
      'shape',
      unless(
        v.choice('shape'),
        'automatic',
        'GlassButtonShape.${v.choice('shape')}',
      ),
    ),
    (
      'role',
      v.choice('state') == 'destructive' ? 'GlassActionRole.destructive' : null,
    ),
    (
      'accentColor',
      accent == null || (variant != 'prominent' && variant != 'tinted')
          ? null
          : 'const ${dartColour(accent)}',
    ),
    ('borderRadius', radius >= 32 ? null : radius.round().toString()),
    ('semanticsLabel', iconOnly ? "'${_labels[icon]}'" : null),
    ('onPressed', v.choice('state') == 'disabled' ? 'null' : 'save'),
    ('child', child),
  ]);
}

Widget _build(BuildContext context, Values v, SetValue set) {
  final GlassButtonVariant variant = GlassButtonVariant.values.byName(
    v.choice('variant'),
  );
  final String icon = v.choice('icon');
  final bool iconOnly = variant == GlassButtonVariant.icon;
  final double radius = v.number('radius');
  return Center(
    // The largest sizes are made to fit a narrow stage.
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: GlassButton(
        variant: variant,
        controlSize: GlassControlSize.values.byName(v.choice('size')),
        shape: GlassButtonShape.values.byName(v.choice('shape')),
        role: v.choice('state') == 'destructive'
            ? GlassActionRole.destructive
            : GlassActionRole.normal,
        accentColor: v.colour('accent'),
        borderRadius: radius >= 32 ? null : radius,
        semanticsLabel: iconOnly ? _labels[icon] : null,
        onPressed: v.choice('state') == 'disabled' ? null : () {},
        child: iconOnly
            ? Icon(
                _icons[icon],
                size: v.choice('size') == 'regular' ? 28 : null,
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != 'text') ...<Widget>[
                    Icon(_icons[icon]),
                    const SizedBox(width: 8),
                  ],
                  Text(_labels[icon]!),
                ],
              ),
      ),
    ),
  );
}

const ComponentSpec buttonSpec = ComponentSpec(
  size: Size(220, 80),
  wallpaper: 'orbits',
  build: _build,
  code: _code,
  controls: <Control<Object>>[
    ChoiceControl(
      'variant',
      'Variant',
      initial: 'regular',
      options: <String, String>{
        'regular': 'Regular',
        'prominent': 'Prominent',
        'tinted': 'Tinted',
        'icon': 'Icon',
      },
    ),
    ChoiceControl(
      'icon',
      'Action',
      initial: 'play',
      options: <String, String>{
        'play': 'Play',
        'add': 'New',
        'share': 'Share',
        'text': 'No icon',
      },
    ),
    ChoiceControl(
      'size',
      'Size',
      initial: 'regular',
      options: <String, String>{
        'mini': 'Mini',
        'small': 'Small',
        'regular': 'Regular',
        'large': 'Large',
        'extraLarge': 'Extra large',
      },
    ),
    ChoiceControl(
      'shape',
      'Shape',
      initial: 'automatic',
      options: <String, String>{
        'automatic': 'Automatic',
        'capsule': 'Capsule',
        'roundedRectangle': 'Rounded',
        'circle': 'Circle',
      },
    ),
    ChoiceControl(
      'state',
      'State',
      initial: 'normal',
      options: <String, String>{
        'normal': 'Normal',
        'destructive': 'Destructive',
        'disabled': 'Disabled',
      },
    ),
    NumberControl(
      'radius',
      'Corner radius',
      initial: 32,
      min: 8,
      max: 32,
      unit: ' px',
    ),
    ColourControl(
      'accent',
      'Accent',
      options: <int, String>{
        0: 'Default',
        0xFF7B38C9: 'Violet',
        0xFF1A843B: 'Green',
        0xFFB94311: 'Orange',
        0xFFB51E50: 'Pink',
      },
    ),
  ],
  variants: <Variant>[
    Variant('Regular', <String, Object>{}),
    Variant('Prominent', <String, Object>{
      'variant': 'prominent',
      'size': 'extraLarge',
    }),
    Variant('Destructive', <String, Object>{
      'state': 'destructive',
      'icon': 'share',
      'shape': 'roundedRectangle',
    }),
    Variant('Small circle', <String, Object>{
      'variant': 'icon',
      'icon': 'add',
      'shape': 'circle',
      'size': 'small',
    }),
    Variant('Disabled', <String, Object>{'state': 'disabled'}),
  ],
);
