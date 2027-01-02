import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controls/controls.dart';

String _code(Values v) {
  final int steps = v.number('steps').round();
  final Color? colour = v.colour('colour');
  return dartCall('GlassSlider', <(String, String?)>[
    ('value', 'volume'),
    ('divisions', steps == 0 ? null : '$steps'),
    ('showTicks', v.flag('ticks') ? 'true' : null),
    ('neutralValue', v.flag('neutral') ? '0.5' : null),
    ('minimumLabel', v.flag('labels') ? 'const Icon(Icons.volume_mute)' : null),
    ('maximumLabel', v.flag('labels') ? 'const Icon(Icons.volume_up)' : null),
    ('showThumb', v.flag('thumb') ? null : 'false'),
    ('activeColor', colour == null ? null : 'const ${dartColour(colour)}'),
    ('semanticsLabel', "'Volume'"),
    (
      'onChanged',
      v.flag('enabled') ? '(v) => setState(() => volume = v)' : 'null',
    ),
  ]);
}

Widget _build(BuildContext context, Values v, SetValue set) {
  final int steps = v.number('steps').round();
  final double value = v.number('value').clamp(0, 1);
  final AppleThemeData theme = AppleTheme.of(context);
  return Center(
    child: GlassSurface(
      borderRadius: 28,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.volume_up_rounded,
                size: 18,
                color: theme.colors.label,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Volume',
                  style: theme.typography.subheadline.copyWith(
                    color: theme.colors.label,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${(value * 100).round()} %',
                style: theme.typography.subheadline.copyWith(
                  color: theme.colors.label,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
          GlassSlider(
            value: value,
            divisions: steps == 0 ? null : steps,
            showTicks: v.flag('ticks'),
            neutralValue: v.flag('neutral') ? 0.5 : null,
            minimumLabel: v.flag('labels')
                ? const Icon(Icons.volume_mute_rounded)
                : null,
            maximumLabel: v.flag('labels')
                ? const Icon(Icons.volume_up_rounded)
                : null,
            showThumb: v.flag('thumb'),
            activeColor: v.colour('colour'),
            semanticsLabel: 'Volume',
            onChanged: v.flag('enabled')
                ? (double to) => set('value', to)
                : null,
          ),
        ],
      ),
    ),
  );
}

const ComponentSpec sliderSpec = ComponentSpec(
  size: Size(280, 110),
  wallpaper: 'ribbon',
  build: _build,
  code: _code,
  controls: <Control<Object>>[
    NumberControl('value', 'Value', initial: 0.6, min: 0, max: 1, digits: 2),
    CountControl('steps', 'Divisions', initial: 0, min: 0, max: 10),
    FlagControl('ticks', 'Ticks at the divisions'),
    FlagControl('labels', 'End labels'),
    FlagControl('neutral', 'Fills from the middle'),
    FlagControl('thumb', 'Thumb', initial: true),
    FlagControl('enabled', 'Enabled', initial: true),
    ColourControl(
      'colour',
      'Track colour',
      options: <int, String>{
        0: 'Default',
        0xFFA550F0: 'Violet',
        0xFF2BB856: 'Green',
        0xFFFF9F0A: 'Amber',
        0xFFF5386F: 'Pink',
      },
    ),
  ],
  variants: <Variant>[
    Variant('Smooth', <String, Object>{}),
    Variant('Ticks and labels', <String, Object>{
      'steps': 5.0,
      'value': 0.4,
      'ticks': true,
      'labels': true,
    }),
    Variant('From the middle', <String, Object>{
      'neutral': true,
      'value': 0.25,
    }),
    Variant('No thumb', <String, Object>{
      'thumb': false,
      'value': 0.8,
      'colour': 0xFFFF9F0A,
    }),
    Variant('Disabled', <String, Object>{'enabled': false}),
  ],
);
