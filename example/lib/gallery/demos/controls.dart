import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../entry.dart';

Widget _row(List<Widget> children) => Wrap(
  spacing: 12,
  runSpacing: 12,
  alignment: WrapAlignment.center,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

Widget _buttons(BuildContext context, {bool enabled = true}) {
  final VoidCallback? press = enabled ? () {} : null;
  return _row(<Widget>[
    GlassButton(
      onPressed: press,
      variant: GlassButtonVariant.prominent,
      child: const Text('Prominent'),
    ),
    GlassButton(onPressed: press, child: const Text('Regular')),
    GlassButton(
      onPressed: press,
      variant: GlassButtonVariant.tinted,
      child: const Text('Tinted'),
    ),
    GlassButton(
      onPressed: press,
      variant: GlassButtonVariant.icon,
      semanticsLabel: 'Add',
      child: const Icon(Icons.add_rounded),
    ),
  ]);
}

Widget _chips(BuildContext context) => Keep<Set<String>>(
  const <String>{'Music', 'Podcasts', 'Books'},
  (BuildContext context, Set<String> on, ValueChanged<Set<String>> set) =>
      _row(<Widget>[
        for (final String name in const <String>['Music', 'Podcasts'])
          GlassChip(
            label: name,
            selected: on.contains(name),
            onPressed: () => set(<String>{...on}..toggle(name)),
          ),
        GlassChip(
          label: 'Live',
          icon: const Icon(Icons.sensors_rounded),
          onPressed: () {},
        ),
        if (on.contains('Books'))
          GlassChip(
            label: 'Books',
            onDeleted: () => set(<String>{...on}..remove('Books')),
          ),
      ]),
);

extension on Set<String> {
  void toggle(String v) => contains(v) ? remove(v) : add(v);
}

Widget _segments(BuildContext context, {bool enabled = true}) => Keep<int>(
  0,
  (BuildContext context, int v, ValueChanged<int> set) =>
      GlassSegmentedControl<int>(
        children: const <int, Widget>{
          0: Text('Day'),
          1: Text('Week'),
          2: Text('Month'),
        },
        groupValue: v,
        onValueChanged: enabled ? set : null,
      ),
);

Widget _slider(BuildContext context, {bool enabled = true}) => Keep<double>(
  0.6,
  (BuildContext context, double v, ValueChanged<double> set) => GlassSlider(
    value: v,
    onChanged: enabled ? set : null,
    semanticsLabel: 'Volume',
  ),
);

Widget _switch(bool initial, String label, {bool enabled = true}) => Keep<bool>(
  initial,
  (BuildContext context, bool v, ValueChanged<bool> set) => GlassSwitch(
    value: v,
    onChanged: enabled ? set : null,
    semanticsLabel: label,
  ),
);

Widget _stepper(BuildContext context, {bool enabled = true}) => Keep<double>(
  2,
  (BuildContext context, double v, ValueChanged<double> set) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Plate(
        child: Text(
          '${v.round()} guests',
          style: AppleTheme.of(context).typography.headline.copyWith(
            color: AppleTheme.of(context).colors.label,
          ),
        ),
      ),
      GlassStepper(
        value: v,
        max: 8,
        onChanged: enabled ? set : null,
        semanticsLabel: 'Guests',
      ),
    ],
  ),
);

Widget _pages(BuildContext context) => Keep<int>(
  1,
  (BuildContext context, int v, ValueChanged<int> set) =>
      GlassPageControl(count: 5, currentIndex: v, onChanged: set),
);

Widget _progress(BuildContext context) => const GlassCard(
  padding: EdgeInsets.all(22),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      GlassProgress.linear(value: 0.65, semanticsLabel: 'Download'),
      SizedBox(height: 28),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          GlassProgress.circular(value: 0.65, size: 44, thickness: 5),
          SizedBox(width: 32),
          GlassProgress.circular(
            size: 44,
            thickness: 5,
            semanticsLabel: 'Loading',
          ),
        ],
      ),
    ],
  ),
);

Widget _badged(
  IconData icon,
  String label, {
  int? count,
  String? text,
  bool dot = false,
}) => GlassBadge(
  count: count,
  label: text,
  semanticsLabel: dot ? 'New' : null,
  child: GlassButton(
    onPressed: () {},
    variant: GlassButtonVariant.icon,
    semanticsLabel: label,
    padding: const EdgeInsets.all(14),
    child: Icon(icon),
  ),
);

Widget _badges(BuildContext context) => _row(<Widget>[
  _badged(Icons.mail_outline_rounded, 'Mail', count: 3),
  _badged(Icons.notifications_none_rounded, 'Notifications', count: 128),
  _badged(Icons.chat_bubble_outline_rounded, 'Messages', dot: true),
  _badged(Icons.storefront_outlined, 'Store', text: 'NEW'),
]);

final List<Demo> controlEntries = <Demo>[
  Demo(
    slug: 'button',
    height: 110,
    shotWidth: 390,
    width: 390,
    demo: _buttons,
    states: <(String, WidgetBuilder)>[
      ('Disabled', (BuildContext context) => _buttons(context, enabled: false)),
    ],
  ),
  Demo(slug: 'chip', height: 110, shotWidth: 300, demo: _chips),
  Demo(
    slug: 'segmented-control',
    height: 50,
    shotWidth: 280,
    demo: _segments,
    width: 280,
    states: <(String, WidgetBuilder)>[
      (
        'Disabled',
        (BuildContext context) => _segments(context, enabled: false),
      ),
    ],
  ),
  Demo(
    slug: 'slider',
    height: 40,
    shotWidth: 260,
    demo: _slider,
    width: 260,
    states: <(String, WidgetBuilder)>[
      ('Disabled', (BuildContext context) => _slider(context, enabled: false)),
    ],
  ),
  Demo(
    slug: 'switch',
    height: 60,
    shotWidth: 180,
    demo: (BuildContext context) => Transform.scale(
      scale: 1.4,
      child: _row(<Widget>[
        _switch(true, 'Wi-Fi'),
        _switch(false, 'Bluetooth'),
      ]),
    ),
    states: <(String, WidgetBuilder)>[
      (
        'Disabled',
        (BuildContext context) => _row(<Widget>[
          _switch(true, 'Wi-Fi', enabled: false),
          _switch(false, 'Bluetooth', enabled: false),
        ]),
      ),
    ],
  ),
  Demo(
    slug: 'stepper',
    height: 50,
    shotWidth: 260,
    demo: _stepper,
    states: <(String, WidgetBuilder)>[
      ('Disabled', (BuildContext context) => _stepper(context, enabled: false)),
    ],
  ),
  Demo(slug: 'page-control', height: 40, shotWidth: 170, demo: _pages),
  Demo(
    slug: 'progress',
    height: 160,
    shotWidth: 240,
    demo: _progress,
    width: 240,
  ),
  Demo(slug: 'badge', height: 70, shotWidth: 236, demo: _badges),
];
