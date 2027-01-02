/// Live stages of the pickers.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog/look.dart';
import '../controls/controls.dart';
import '../entry.dart';
import 'common.dart';

// Picker

const List<String> _repeats = <String>[
  'Never',
  'Daily',
  'Weekly',
  'Monthly',
  'Yearly',
  'Custom',
];

String _pickerCode(Values v) {
  final String options = <String>[
    for (int i = 0; i < v.number('count').round(); i++) "$i: '${_repeats[i]}'",
  ].join(', ');
  return dartCall('GlassPicker<int>', <(String, String?)>[
    ('options', 'const {$options}'),
    ('value', 'view'),
    (
      'onChanged',
      v.flag('enabled') ? '(v) => setState(() => view = v)' : 'null',
    ),
    ('semanticsLabel', "'Repeat'"),
    ('style', v.choice('style') == 'wheel' ? 'GlassPickerStyle.wheel' : null),
  ]);
}

Widget _picker(BuildContext context, Values v, SetValue set) {
  final int count = v.number('count').round();
  final bool wheel = v.choice('style') == 'wheel';
  return Center(
    child: Keep<int>(2, (
      BuildContext context,
      int at,
      ValueChanged<int> choose,
    ) {
      final Widget picker = GlassPicker<int>(
        options: <int, String>{for (int i = 0; i < count; i++) i: _repeats[i]},
        value: at.clamp(0, count - 1),
        onChanged: v.flag('enabled') ? choose : null,
        semanticsLabel: 'Repeat',
        style: wheel ? GlassPickerStyle.wheel : GlassPickerStyle.menu,
      );
      // A wheel of small words lies on a frosted card, as it would in an app.
      if (wheel) {
        return GlassCard(
          // A look that is being tried comes with the theme.
          spec: LookScope.of(context) == null ? GlassOpticalSpec.frosted : null,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: SizedBox(width: 200, child: picker),
        );
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: <Widget>[pane(context, say(context, 'Repeat')), picker],
      );
    }),
  );
}

const ComponentSpec pickerSpec = ComponentSpec(
  size: Size(280, 210),
  wallpaper: 'arcs',
  calm: true,
  build: _picker,
  code: _pickerCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'style',
      'Style',
      initial: 'menu',
      options: <String, String>{'menu': 'Menu', 'wheel': 'Wheel'},
    ),
    CountControl('count', 'Options', initial: 4, min: 2, max: 6),
    FlagControl('enabled', 'Enabled', initial: true),
  ],
  variants: <Variant>[
    Variant('Wheel', <String, Object>{'style': 'wheel', 'count': 5.0}),
    Variant('Menu', <String, Object>{}),
    Variant('Disabled', <String, Object>{'enabled': false}),
    Variant('Long wheel', <String, Object>{'style': 'wheel', 'count': 6.0}),
  ],
);

// Date picker

final DateTime _day = DateTime(2027, 3, 14, 9, 30);

String _dateCode(Values v) {
  final String mode = v.choice('mode');
  final bool enabled = v.flag('enabled');
  return dartCall('GlassDatePicker', <(String, String?)>[
    ('value', 'due'),
    ('onChanged', enabled ? '(v) => setState(() => due = v)' : 'null'),
    ('mode', mode == 'date' ? null : 'GlassDatePickerMode.$mode'),
    (
      'style',
      v.choice('style') == 'graphical'
          ? 'GlassDatePickerStyle.graphical'
          : null,
    ),
    ('use24HourFormat', v.flag('clock') ? 'true' : null),
    ('firstDayOfWeek', v.flag('sunday') ? 'DateTime.sunday' : null),
  ]);
}

Widget _date(BuildContext context, Values v, SetValue set) => Center(
  child: FittedBox(
    fit: BoxFit.scaleDown,
    child: Keep<DateTime>(_day, (
      BuildContext context,
      DateTime value,
      ValueChanged<DateTime> change,
    ) {
      final bool graphical = v.choice('style') == 'graphical';
      final Widget picker = GlassDatePicker(
        value: value,
        onChanged: v.flag('enabled') ? change : null,
        mode: GlassDatePickerMode.values.byName(v.choice('mode')),
        style: graphical
            ? GlassDatePickerStyle.graphical
            : GlassDatePickerStyle.compact,
        use24HourFormat: v.flag('clock'),
        firstDayOfWeek: v.flag('sunday') ? DateTime.sunday : DateTime.monday,
      );
      if (graphical) return SizedBox(width: 320, child: picker);
      return picker;
    }),
  ),
);

const ComponentSpec datePickerSpec = ComponentSpec(
  size: Size(340, 430),
  wallpaper: 'arcs',
  build: _date,
  code: _dateCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'mode',
      'Picks',
      initial: 'date',
      options: <String, String>{
        'date': 'Date',
        'time': 'Time',
        'dateAndTime': 'Both',
      },
    ),
    ChoiceControl(
      'style',
      'Style',
      initial: 'graphical',
      options: <String, String>{'compact': 'Compact', 'graphical': 'Graphical'},
    ),
    FlagControl('clock', '24-hour clock'),
    FlagControl('sunday', 'Week starts on Sunday'),
    FlagControl('enabled', 'Enabled', initial: true),
  ],
  variants: <Variant>[
    Variant('Calendar', <String, Object>{}),
    Variant('Compact', <String, Object>{'style': 'compact'}),
    Variant('Time wheels', <String, Object>{'mode': 'time'}),
    Variant('Date and time', <String, Object>{
      'style': 'compact',
      'mode': 'dateAndTime',
    }),
  ],
);

// Colour picker

String _colourPickerCode(Values v) =>
    dartCall('GlassColorPicker', <(String, String?)>[
      ('color', 'colour'),
      (
        'onChanged',
        v.flag('enabled') ? '(v) => setState(() => colour = v)' : 'null',
      ),
      ('semanticsLabel', "'Accent colour'"),
      (
        'style',
        v.choice('style') == 'inline' ? 'GlassColorPickerStyle.inline' : null,
      ),
      ('supportsOpacity', unless(v.flag('opacity'), true, 'false')),
    ]);

Widget _colourPicker(BuildContext context, Values v, SetValue set) => Center(
  child: FittedBox(
    fit: BoxFit.scaleDown,
    child: Keep<Color>(const Color(0xFF007AFF), (
      BuildContext context,
      Color colour,
      ValueChanged<Color> change,
    ) {
      final bool inline = v.choice('style') == 'inline';
      final Widget picker = GlassColorPicker(
        color: colour,
        onChanged: v.flag('enabled') ? change : null,
        semanticsLabel: 'Accent colour',
        style: inline
            ? GlassColorPickerStyle.inline
            : GlassColorPickerStyle.compact,
        supportsOpacity: v.flag('opacity'),
      );
      if (inline) return SizedBox(width: 320, child: picker);
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: <Widget>[
          pane(context, say(context, 'Accent colour')),
          picker,
        ],
      );
    }),
  ),
);

const ComponentSpec colorPickerSpec = ComponentSpec(
  size: Size(340, 390),
  wallpaper: 'ribbon',
  build: _colourPicker,
  code: _colourPickerCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'style',
      'Style',
      initial: 'inline',
      options: <String, String>{'compact': 'Well', 'inline': 'Inline'},
    ),
    FlagControl('opacity', 'Opacity', initial: true),
    FlagControl('enabled', 'Enabled', initial: true),
  ],
  variants: <Variant>[
    Variant('Inline', <String, Object>{}),
    Variant('No opacity', <String, Object>{'opacity': false}),
    Variant('Well', <String, Object>{'style': 'compact'}),
    Variant('Disabled', <String, Object>{'enabled': false}),
  ],
);
