/// Live stages of the smaller controls.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog/look.dart';
import '../controls/controls.dart';
import '../entry.dart';
import 'common.dart';

// Chip

const List<(String, String, IconData)> _kinds = <(String, String, IconData)>[
  ('Music', 'music_note', Icons.music_note_rounded),
  ('Podcasts', 'mic', Icons.mic_rounded),
  ('Books', 'menu_book', Icons.menu_book_rounded),
  ('Radio', 'radio', Icons.radio_rounded),
  ('Live', 'sensors', Icons.sensors_rounded),
];

String _chipCode(Values v) {
  final int count = v.number('count').round();
  final bool removable = v.flag('removable');
  final String chips = <String>[
    for (final (String name, String icon, _) in _kinds.take(count))
      dartCall('GlassChip', <(String, String?)>[
        ('label', "'$name'"),
        ('icon', v.flag('icons') ? 'const Icon(Icons.$icon)' : null),
        ('selected', "chosen.contains('$name')"),
        ('onPressed', v.flag('enabled') ? "() => toggle('$name')" : null),
        ('onDeleted', removable ? "() => remove('$name')" : null),
      ]).replaceAll('\n', '\n    '),
  ].join(',\n    ');
  return dartCall('Wrap', <(String, String?)>[
    ('spacing', '8'),
    ('runSpacing', '8'),
    ('children', '[\n    $chips,\n  ]'),
  ]);
}

Widget _chip(BuildContext context, Values v, SetValue set) {
  final int count = v.number('count').round();
  return Center(
    child: SizedBox(
      width: 360,
      child: Keep<(Set<String>, Set<String>)>(
        (const <String>{'Music', 'Books'}, const <String>{}),
        (
          BuildContext context,
          (Set<String>, Set<String>) now,
          ValueChanged<(Set<String>, Set<String>)> change,
        ) {
          final (Set<String> on, Set<String> gone) = now;
          final Set<String> removed = v.flag('removable')
              ? gone
              : const <String>{};
          final List<(String, String, IconData)> shown = _kinds
              .take(count)
              .toList();
          final int chosen = shown
              .where((k) => on.contains(k.$1) && !removed.contains(k.$1))
              .length;
          return Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: <Widget>[
              pane(
                context,
                say(context, 'Show in your library: $chosen chosen'),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: <Widget>[
                  for (final (String name, _, IconData icon) in shown)
                    if (!removed.contains(name))
                      GlassChip(
                        label: name,
                        icon: v.flag('icons') ? Icon(icon) : null,
                        selected: on.contains(name),
                        onPressed: v.flag('enabled')
                            ? () => change((
                                on.contains(name)
                                    ? on.difference(<String>{name})
                                    : <String>{...on, name},
                                gone,
                              ))
                            : null,
                        onDeleted: v.flag('removable')
                            ? () => change((on, <String>{...gone, name}))
                            : null,
                      ),
                  if (removed.isNotEmpty)
                    GlassChip(
                      label: 'Put back',
                      onPressed: () => change((on, const <String>{})),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    ),
  );
}

const ComponentSpec chipSpec = ComponentSpec(
  size: Size(370, 220),
  wallpaper: 'arcs',
  build: _chip,
  code: _chipCode,
  controls: <Control<Object>>[
    CountControl('count', 'Chips', initial: 4, min: 2, max: 5),
    FlagControl('icons', 'Icons', initial: true),
    FlagControl('enabled', 'Can be chosen', initial: true),
    FlagControl('removable', 'Can be removed'),
  ],
  variants: <Variant>[
    Variant('Filter', <String, Object>{}),
    Variant('Words only', <String, Object>{'icons': false}),
    Variant('Removable', <String, Object>{'removable': true, 'count': 3.0}),
    Variant('Read only', <String, Object>{'enabled': false}),
  ],
);

// Segmented control

const List<(String, String, List<double>)> _spans =
    <(String, String, List<double>)>[
      ('Day', '6 240 steps', <double>[0.2, 0.5, 0.9, 0.4, 0.6, 0.8, 0.3]),
      ('Week', '48 900 steps', <double>[0.6, 0.4, 0.7, 1, 0.5, 0.8, 0.9]),
      ('Month', '201 300 steps', <double>[0.7, 0.9, 0.6, 0.8, 1, 0.9, 0.7]),
      ('Year', '2.4 million steps', <double>[0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1]),
    ];

String _segmentsCode(Values v) {
  final int count = v.number('count').round();
  final String children = <String>[
    for (int i = 0; i < count; i++) "$i: Text('${_spans[i].$1}')",
  ].join(', ');
  return dartCall('GlassSegmentedControl<int>', <(String, String?)>[
    ('children', 'const {$children}'),
    ('groupValue', 'view'),
    (
      'onValueChanged',
      v.flag('enabled') ? '(v) => setState(() => view = v)' : 'null',
    ),
    ('padding', 'const EdgeInsets.all(${n(v.number('padding'))})'),
    ('borderRadius', n(v.number('radius'))),
  ]);
}

Widget _segments(BuildContext context, Values v, SetValue set) {
  final int count = v.number('count').round();
  return Center(
    child: SizedBox(
      width: 300,
      child: Keep<int>(1, (
        BuildContext context,
        int chosen,
        ValueChanged<int> choose,
      ) {
        final int at = chosen.clamp(0, count - 1);
        final (String name, String total, List<double> bars) = _spans[at];
        return Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: <Widget>[
            GlassSegmentedControl<int>(
              children: <int, Widget>{
                for (int i = 0; i < count; i++) i: Text(_spans[i].$1),
              },
              groupValue: at,
              onValueChanged: v.flag('enabled') ? choose : null,
              padding: EdgeInsets.all(v.number('padding')),
              borderRadius: v.number('radius'),
            ),
            pane(
              context,
              padding: const EdgeInsets.all(14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: <Widget>[
                  say(context, '$name: $total'),
                  SizedBox(
                    height: 72,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: 10,
                      children: <Widget>[
                        for (final double h in bars)
                          Expanded(
                            child: AnimatedContainer(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 240),
                              curve: Curves.easeOutCubic,
                              height: 72 * h,
                              decoration: BoxDecoration(
                                color: inkOf(context).withValues(alpha: 0.75),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    ),
  );
}

const ComponentSpec segmentedSpec = ComponentSpec(
  size: Size(320, 210),
  wallpaper: 'grid',
  build: _segments,
  code: _segmentsCode,
  controls: <Control<Object>>[
    CountControl('count', 'Segments', initial: 3, min: 2, max: 4),
    FlagControl('enabled', 'Enabled', initial: true),
    NumberControl(
      'radius',
      'Corner radius',
      initial: 22,
      min: 6,
      max: 24,
      unit: ' px',
    ),
    NumberControl(
      'padding',
      'Room round the pill',
      initial: 3,
      min: 2,
      max: 8,
      unit: ' px',
    ),
  ],
  variants: <Variant>[
    Variant('Capsule', <String, Object>{}),
    Variant('Four views', <String, Object>{'count': 4.0}),
    Variant('Squarer', <String, Object>{'radius': 10.0}),
    Variant('Disabled', <String, Object>{'enabled': false}),
  ],
);

// Switch

String _switchCode(Values v) => dartCall('GlassSwitch', <(String, String?)>[
  ('value', 'wifi'),
  ('onChanged', v.flag('enabled') ? '(v) => setState(() => wifi = v)' : 'null'),
  ('activeColor', colourCode(v.colour('colour'))),
  ('semanticsLabel', "'Wi-Fi'"),
]);

Widget _switch(BuildContext context, Values v, SetValue set) => Center(
  child: SizedBox(
    width: 240,
    child: Keep<(bool, bool)>((false, true), (
      BuildContext context,
      (bool, bool) other,
      ValueChanged<(bool, bool)> change,
    ) {
      Widget row(
        IconData icon,
        String name,
        bool value,
        ValueChanged<bool> to,
      ) => Row(
        children: <Widget>[
          pane(
            context,
            radius: 24,
            SizedBox(
              width: 130,
              child: Row(
                spacing: 10,
                children: <Widget>[
                  Icon(icon, size: 20, color: inkOf(context)),
                  Expanded(child: say(context, name)),
                ],
              ),
            ),
          ),
          const Spacer(),
          GlassSwitch(
            value: value,
            onChanged: v.flag('enabled') ? to : null,
            activeColor: v.colour('colour'),
            semanticsLabel: name,
          ),
        ],
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: <Widget>[
          row(
            Icons.wifi_rounded,
            'Wi-Fi',
            v.flag('value'),
            (bool to) => set('value', to),
          ),
          row(
            Icons.bluetooth_rounded,
            'Bluetooth',
            other.$1,
            (bool to) => change((to, other.$2)),
          ),
          row(
            Icons.flight_rounded,
            'Flight mode',
            other.$2,
            (bool to) => change((other.$1, to)),
          ),
        ],
      );
    }),
  ),
);

const ComponentSpec switchSpec = ComponentSpec(
  size: Size(260, 180),
  wallpaper: 'ribbon',
  build: _switch,
  code: _switchCode,
  controls: <Control<Object>>[
    FlagControl('value', 'Wi-Fi is on', initial: true),
    FlagControl('enabled', 'Enabled', initial: true),
    ColourControl(
      'colour',
      'Track colour',
      options: <int, String>{
        0: 'Default',
        0xFF007AFF: 'Blue',
        0xFFA550F0: 'Violet',
        0xFFFF9F0A: 'Amber',
        0xFFF5386F: 'Pink',
      },
    ),
  ],
  variants: <Variant>[
    Variant('On', <String, Object>{}),
    Variant('Off', <String, Object>{'value': false}),
    Variant('Tinted', <String, Object>{'colour': 0xFFFF9F0A}),
    Variant('Disabled', <String, Object>{'enabled': false}),
  ],
);

// Stepper

String _stepperCode(Values v) {
  final String step = v.choice('step');
  return dartCall('GlassStepper', <(String, String?)>[
    ('value', 'guests'),
    ('min', unless(n(v.number('min')), '0', n(v.number('min')))),
    ('max', n(v.number('max'))),
    ('step', unless(step, '1', step)),
    (
      'onChanged',
      v.flag('enabled') ? '(v) => setState(() => guests = v)' : 'null',
    ),
    ('semanticsLabel', "'Guests'"),
  ]);
}

Widget _stepper(BuildContext context, Values v, SetValue set) {
  final double min = v.number('min').roundToDouble();
  final double max = v.number('max').roundToDouble();
  final double guests = v.number('value').roundToDouble().clamp(min, max);
  return Center(
    child: SizedBox(
      width: 280,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: <Widget>[
          pane(
            context,
            padding: const EdgeInsets.all(16),
            Row(
              spacing: 12,
              children: <Widget>[
                Icon(Icons.restaurant_rounded, size: 30, color: inkOf(context)),
                Expanded(
                  child: titled(
                    context,
                    'Harbour Table',
                    'Friday, 19:30, by the window',
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: <Widget>[
              pane(
                context,
                radius: 24,
                say(context, '${guests.round()} guests', size: 18),
              ),
              const Spacer(),
              GlassStepper(
                value: guests,
                min: min,
                max: max,
                step: double.parse(v.choice('step')),
                onChanged: v.flag('enabled')
                    ? (double to) => set('value', to)
                    : null,
                semanticsLabel: 'Guests',
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

const ComponentSpec stepperSpec = ComponentSpec(
  size: Size(290, 160),
  wallpaper: 'orbits',
  build: _stepper,
  code: _stepperCode,
  controls: <Control<Object>>[
    CountControl('value', 'Guests', initial: 4, min: 0, max: 12),
    CountControl('min', 'Smallest', initial: 1, min: 0, max: 3),
    CountControl('max', 'Largest', initial: 8, min: 4, max: 12),
    ChoiceControl(
      'step',
      'Step',
      initial: '1',
      options: <String, String>{'1': 'One', '2': 'Two'},
    ),
    FlagControl('enabled', 'Enabled', initial: true),
  ],
  variants: <Variant>[
    Variant('Booking', <String, Object>{}),
    Variant('In pairs', <String, Object>{'step': '2', 'min': 2.0}),
    Variant('At the limit', <String, Object>{'value': 8.0}),
    Variant('Disabled', <String, Object>{'enabled': false}),
  ],
);

// Page control

const List<(String, Color, Color, IconData)> _places =
    <(String, Color, Color, IconData)>[
      ('Fjord', Color(0xFF0B4F8A), Color(0xFF38BDF8), Icons.sailing_rounded),
      ('Dunes', Color(0xFF9A3412), Color(0xFFFBBF24), Icons.wb_sunny_rounded),
      ('Forest', Color(0xFF14532D), Color(0xFF4ADE80), Icons.forest_rounded),
      ('Night', Color(0xFF312E81), Color(0xFFC084FC), Icons.nightlight_round),
    ];

String _pagesCode(Values v) => dartCall('GlassPageControl', <(String, String?)>[
  ('count', n(v.number('count'))),
  ('currentIndex', 'page'),
  ('onChanged', v.flag('tappable') ? '(i) => setState(() => page = i)' : null),
  ('semanticsLabel', "'Place'"),
]);

Widget _pages(BuildContext context, Values v, SetValue set) {
  final int count = v.number('count').round();
  final int page = (v.number('page').round() - 1).clamp(0, count - 1);
  final (String name, Color from, Color to, IconData icon) =
      _places[page % _places.length];
  void go(int i) => set('page', (i.clamp(0, count - 1) + 1).toDouble());
  return Center(
    child: SizedBox(
      width: 300,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: <Widget>[
          GestureDetector(
            onHorizontalDragEnd: (DragEndDetails d) =>
                go(page + (d.primaryVelocity! < 0 ? 1 : -1)),
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              height: 150,
              decoration: ShapeDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[from, to],
                ),
                shape: const SuperellipseBorder(radius: 28),
              ),
              child: Stack(
                children: <Widget>[
                  Center(child: Icon(icon, size: 72, color: Colors.white)),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: pane(context, say(context, name)),
                  ),
                ],
              ),
            ),
          ),
          GlassPageControl(
            count: count,
            currentIndex: page,
            onChanged: v.flag('tappable') ? go : null,
            semanticsLabel: 'Place',
          ),
        ],
      ),
    ),
  );
}

const ComponentSpec pageControlSpec = ComponentSpec(
  size: Size(310, 220),
  wallpaper: 'mercury',
  build: _pages,
  code: _pagesCode,
  controls: <Control<Object>>[
    CountControl('count', 'Pages', initial: 4, min: 2, max: 8),
    CountControl('page', 'Current page', initial: 1, min: 1, max: 8),
    FlagControl('tappable', 'Tapping moves', initial: true),
  ],
  variants: <Variant>[
    Variant('Four places', <String, Object>{}),
    Variant('Many', <String, Object>{'count': 8.0, 'page': 5.0}),
    Variant('Only shows', <String, Object>{'tappable': false}),
  ],
);

// Progress

String _progressCode(Values v) {
  final String kind = v.choice('kind');
  final double thick = v.number('thickness');
  return dartCall('GlassProgress.$kind', <(String, String?)>[
    ('value', v.flag('unknown') ? null : n(v.number('value'), 2)),
    ('thickness', n(thick)),
    ('size', kind == 'circular' ? n(v.number('size')) : null),
    ('color', colourCode(v.colour('colour'))),
    ('semanticsLabel', "'Download'"),
  ]);
}

Widget _progress(BuildContext context, Values v, SetValue set) {
  final bool ring = v.choice('kind') == 'circular';
  final double? value = v.flag('unknown')
      ? null
      : v.number('value').clamp(0, 1).toDouble();
  return Center(
    child: GlassCard(
      spec: LookScope.of(context) == null ? GlassOpticalSpec.iosClear : null,
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: 240,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: <Widget>[
            titled(
              context,
              'Offline maps: Oslo',
              value == null
                  ? 'Waiting for the server'
                  : '${(value * 126).round()} of 126 MB',
            ),
            ring
                ? GlassProgress.circular(
                    value: value,
                    thickness: v.number('thickness'),
                    size: v.number('size'),
                    color: v.colour('colour'),
                    semanticsLabel: 'Download',
                  )
                : GlassProgress.linear(
                    value: value,
                    thickness: v.number('thickness'),
                    color: v.colour('colour'),
                    semanticsLabel: 'Download',
                  ),
          ],
        ),
      ),
    ),
  );
}

const ComponentSpec progressSpec = ComponentSpec(
  size: Size(290, 180),
  wallpaper: 'ribbon',
  build: _progress,
  code: _progressCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'kind',
      'Shape',
      initial: 'linear',
      options: <String, String>{'linear': 'Bar', 'circular': 'Ring'},
    ),
    NumberControl('value', 'Value', initial: 0.65, min: 0, max: 1, digits: 2),
    FlagControl('unknown', 'Unknown wait'),
    NumberControl(
      'thickness',
      'Thickness',
      initial: 8,
      min: 3,
      max: 12,
      unit: ' px',
    ),
    NumberControl(
      'size',
      'Ring size',
      initial: 64,
      min: 32,
      max: 80,
      unit: ' px',
    ),
    ColourControl(
      'colour',
      'Colour',
      options: <int, String>{
        0: 'Default',
        0xFF2BB856: 'Green',
        0xFFFF9F0A: 'Amber',
        0xFFF5386F: 'Pink',
      },
    ),
  ],
  variants: <Variant>[
    Variant('Bar', <String, Object>{}),
    Variant('Ring', <String, Object>{'kind': 'circular'}),
    Variant('Waiting', <String, Object>{'kind': 'circular', 'unknown': true}),
    Variant('Done', <String, Object>{'value': 1.0, 'colour': 0xFF2BB856}),
  ],
);

// Badge

String _badgeCode(Values v) {
  final String kind = v.choice('kind');
  return dartCall('GlassBadge', <(String, String?)>[
    ('count', kind == 'count' ? n(v.number('count')) : null),
    ('label', kind == 'label' ? "'NEW'" : null),
    ('semanticsLabel', kind == 'dot' ? "'New mail'" : null),
    ('color', colourCode(v.colour('colour'))),
    (
      'child',
      dartCall('GlassButton', <(String, String?)>[
        ('variant', 'GlassButtonVariant.icon'),
        ('semanticsLabel', "'Mail'"),
        ('onPressed', 'openMail'),
        ('child', 'const Icon(Icons.mail_outline)'),
      ]),
    ),
  ]);
}

Widget _badge(BuildContext context, Values v, SetValue set) {
  final String kind = v.choice('kind');
  final int count = v.number('count').round();
  GlassBadge badge(IconData icon, String name, int? number, {String? label}) =>
      GlassBadge(
        count: number,
        label: label,
        semanticsLabel: kind == 'dot' ? 'New' : null,
        color: v.colour('colour'),
        child: GlassButton(
          variant: GlassButtonVariant.icon,
          semanticsLabel: name,
          // A tap on mail brings one more.
          onPressed: () => set('count', (count + 1).clamp(0, 140).toDouble()),
          padding: const EdgeInsets.all(20),
          child: Icon(icon, size: 30),
        ),
      );
  final String? label = kind == 'label' ? 'NEW' : null;
  return Center(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 22,
      children: <Widget>[
        badge(
          Icons.mail_outline_rounded,
          'Mail',
          kind == 'count' ? count : null,
          label: label,
        ),
        badge(
          Icons.chat_bubble_outline_rounded,
          'Messages',
          kind == 'count' ? 2 : null,
          label: label,
        ),
        badge(
          Icons.notifications_none_rounded,
          'Notifications',
          kind == 'count' ? 128 : null,
          label: label,
        ),
      ],
    ),
  );
}

const ComponentSpec badgeSpec = ComponentSpec(
  size: Size(280, 110),
  wallpaper: 'arcs',
  build: _badge,
  code: _badgeCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'kind',
      'Shows',
      initial: 'count',
      options: <String, String>{
        'count': 'Count',
        'label': 'Word',
        'dot': 'Dot',
      },
    ),
    NumberControl('count', 'Mail count', initial: 3, min: 0, max: 140),
    ColourControl(
      'colour',
      'Colour',
      options: <int, String>{
        0: 'Default',
        0xFF0066D6: 'Blue',
        0xFF17803D: 'Green',
        0xFF6B30B0: 'Violet',
      },
    ),
  ],
  variants: <Variant>[
    Variant('Count', <String, Object>{}),
    Variant('Over 99', <String, Object>{'count': 128.0}),
    Variant('Word', <String, Object>{'kind': 'label'}),
    Variant('Dot', <String, Object>{'kind': 'dot'}),
  ],
);
