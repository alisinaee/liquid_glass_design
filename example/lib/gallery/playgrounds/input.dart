/// Live stages of input and content.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog/look.dart';
import '../controls/controls.dart';
import '../entry.dart';
import 'common.dart';

/// A column that becomes smaller instead of overflowing when a choice makes it taller.
Widget _column(List<Widget> children, {double width = 300}) => Center(
  child: FittedBox(
    fit: BoxFit.scaleDown,
    child: SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: children,
      ),
    ),
  ),
);

// Search bar

const Map<String, (String, List<String>)> _sets =
    <String, (String, List<String>)>{
      'songs': (
        'Search songs',
        <String>['Morning Light', 'Harbour Road', 'Paper Moon', 'Low Tide'],
      ),
      'places': (
        'Search places',
        <String>['Harbour Baths', 'Old Library', 'Mill Garden', 'North Pier'],
      ),
      'settings': (
        'Search settings',
        <String>['Appearance', 'Notifications', 'Storage', 'Privacy'],
      ),
    };

String _searchCode(Values v) {
  final String call = v.choice('when');
  return dartCall('GlassSearchBar', <(String, String?)>[
    ('placeholder', "'${_sets[v.choice('what')]!.$1}'"),
    (call, '(query) => setState(() => this.query = query)'),
    ('autofocus', unless(v.flag('autofocus'), false, 'true')),
  ]);
}

Widget _search(BuildContext context, Values v, SetValue set) {
  final (String hint, List<String> all) = _sets[v.choice('what')]!;
  return Keep<String>('', (
    BuildContext context,
    String query,
    ValueChanged<String> change,
  ) {
    final List<String> found = <String>[
      for (final String s in all)
        if (s.toLowerCase().contains(query.toLowerCase())) s,
    ];
    return _column(<Widget>[
      GlassSearchBar(
        placeholder: hint,
        autofocus: v.flag('autofocus'),
        onChanged: v.choice('when') == 'onChanged' ? change : null,
        onSubmitted: v.choice('when') == 'onSubmitted' ? change : null,
      ),
      pane(
        context,
        SizedBox(
          width: double.infinity,
          height: 112,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: <Widget>[
              if (found.isEmpty) say(context, 'Nothing is called “$query”'),
              for (final String s in found) say(context, s, size: 14),
            ],
          ),
        ),
      ),
    ]);
  });
}

const ComponentSpec searchBarSpec = ComponentSpec(
  size: Size(310, 210),
  wallpaper: 'mercury',
  build: _search,
  code: _searchCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'what',
      'Searches',
      initial: 'songs',
      options: <String, String>{
        'songs': 'Songs',
        'places': 'Places',
        'settings': 'Settings',
      },
    ),
    ChoiceControl(
      'when',
      'Answers',
      initial: 'onChanged',
      options: <String, String>{
        'onChanged': 'As you type',
        'onSubmitted': 'On Enter',
      },
    ),
    FlagControl('autofocus', 'Takes the focus'),
  ],
  variants: <Variant>[
    Variant('Songs', <String, Object>{}),
    Variant('Places', <String, Object>{'what': 'places'}),
    Variant('On Enter', <String, Object>{'when': 'onSubmitted'}),
  ],
);

// Text field

const Map<String, (String, String, IconData, String)> _fields =
    <String, (String, String, IconData, String)>{
      'email': (
        'Email',
        'emailAddress',
        Icons.mail_outline_rounded,
        'Enter an email address.',
      ),
      'name': (
        'Name',
        'name',
        Icons.person_outline_rounded,
        'Enter your name.',
      ),
      'note': ('Note', 'multiline', Icons.notes_rounded, 'Write a few words.'),
    };

String _fieldCode(Values v) {
  final (String hint, String keyboard, _, String error) =
      _fields[v.choice('kind')]!;
  final int lines = v.number('lines').round();
  return dartCall('GlassTextField', <(String, String?)>[
    ('placeholder', "'$hint'"),
    ('keyboardType', 'TextInputType.$keyboard'),
    (
      'prefix',
      v.flag('icon')
          ? 'const Icon(Icons.${switch (v.choice('kind')) {
              'email' => 'mail_outline',
              'name' => 'person_outline',
              _ => 'notes',
            }})'
          : null,
    ),
    ('errorText', v.flag('error') ? "'$error'" : null),
    ('obscureText', unless(v.flag('hidden'), false, 'true')),
    ('enabled', unless(v.flag('enabled'), true, 'false')),
    ('maxLines', unless(lines, 1, '$lines')),
  ]);
}

Widget _field(BuildContext context, Values v, SetValue set) {
  final (String hint, String keyboard, IconData icon, String error) =
      _fields[v.choice('kind')]!;
  // A hidden field has one line.
  final int lines = v.flag('hidden') ? 1 : v.number('lines').round();
  return _column(<Widget>[
    pane(context, say(context, 'Join the reading circle', size: 16)),
    GlassTextField(
      key: ValueKey<String>('$keyboard $lines'),
      placeholder: hint,
      keyboardType: switch (keyboard) {
        'emailAddress' => TextInputType.emailAddress,
        'name' => TextInputType.name,
        _ => TextInputType.multiline,
      },
      prefix: v.flag('icon')
          ? Icon(icon, size: 20, color: inkOf(context))
          : null,
      errorText: v.flag('error') ? error : null,
      obscureText: v.flag('hidden'),
      enabled: v.flag('enabled'),
      maxLines: lines,
    ),
  ]);
}

const ComponentSpec textFieldSpec = ComponentSpec(
  size: Size(310, 180),
  wallpaper: 'grid',
  build: _field,
  code: _fieldCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'kind',
      'Asks for',
      initial: 'email',
      options: <String, String>{
        'email': 'Email',
        'name': 'Name',
        'note': 'Note',
      },
    ),
    FlagControl('icon', 'Icon', initial: true),
    FlagControl('error', 'Error'),
    FlagControl('hidden', 'Hidden text'),
    FlagControl('enabled', 'Enabled', initial: true),
    CountControl('lines', 'Lines', initial: 1, min: 1, max: 3),
  ],
  variants: <Variant>[
    Variant('Email', <String, Object>{}),
    Variant('With an error', <String, Object>{'error': true}),
    Variant('A note', <String, Object>{'kind': 'note', 'lines': 3.0}),
    Variant('Disabled', <String, Object>{'enabled': false}),
  ],
);

// Card

String _cardCode(Values v) => dartCall('GlassCard', <(String, String?)>[
  ('tilt', v.flag('tilt3d') ? 'GlassTilt.card' : null),
  ('padding', 'const EdgeInsets.all(${n(v.number('padding'))})'),
  ('borderRadius', n(v.number('radius'))),
  ('onPressed', v.flag('pressable') ? 'openAlbum' : null),
  ('semanticsLabel', v.flag('pressable') ? "'Open the album'" : null),
  ('child', "const Text('Slow Harbour')"),
]);

Widget _card(BuildContext context, Values v, SetValue set) => _column(<Widget>[
  Keep<bool>(
    false,
    (BuildContext context, bool playing, ValueChanged<bool> change) =>
        GlassCard(
          tilt: v.flag('tilt3d') ? tiltOf(context, GlassTilt.card) : null,
          spec: LookScope.of(context) == null
              ? GlassOpticalSpec.iosClear
              : null,
          padding: EdgeInsets.all(v.number('padding')),
          borderRadius: v.number('radius'),
          onPressed: v.flag('pressable') ? () => change(!playing) : null,
          semanticsLabel: v.flag('pressable') ? 'Open the album' : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: <Widget>[
              GlassDepth(
                z: 14,
                child: Container(
                  height: 96,
                  decoration: const ShapeDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[Color(0xFF1E3A8A), Color(0xFFF97316)],
                    ),
                    shape: SuperellipseBorder(radius: 16),
                  ),
                  child: Icon(
                    playing ? Icons.graphic_eq_rounded : Icons.album_rounded,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
              ),
              GlassDepth(
                z: 28,
                child: titled(
                  context,
                  'Slow Harbour',
                  playing ? 'Playing, 11 songs' : 'The Quiet Engines, 11 songs',
                ),
              ),
            ],
          ),
        ),
  ),
], width: 270);

const ComponentSpec cardSpec = ComponentSpec(
  size: Size(280, 210),
  wallpaper: 'orbits',
  build: _card,
  code: _cardCode,
  controls: <Control<Object>>[
    NumberControl(
      'padding',
      'Padding',
      initial: 16,
      min: 8,
      max: 28,
      unit: ' px',
    ),
    NumberControl(
      'radius',
      'Corner radius',
      initial: 28,
      min: 8,
      max: 40,
      unit: ' px',
    ),
    FlagControl('pressable', 'Can be pressed', initial: true),
    FlagControl('tilt3d', '3D'),
  ],
  variants: <Variant>[
    Variant('Album', <String, Object>{'tilt3d': true}),
    Variant('Tight', <String, Object>{
      'padding': 8.0,
      'radius': 16.0,
      'tilt3d': true,
    }),
    Variant('Still', <String, Object>{'pressable': false, 'tilt3d': true}),
  ],
);

// List

String _listCode(Values v) {
  final String tile = dartCall('GlassListTile', <(String, String?)>[
    ('title', "'Bluetooth'"),
    ('subtitle', v.flag('subtitles') ? "'2 devices'" : null),
    ('leading', v.flag('icons') ? 'const Icon(Icons.bluetooth)' : null),
    ('trailing', "const Text('On')"),
    ('showChevron', unless(v.flag('chevrons'), false, 'true')),
    ('onTap', 'openBluetooth'),
  ]);
  return dartCall('GlassListSection', <(String, String?)>[
    ('header', v.flag('header') ? "'Network'" : null),
    ('footer', v.flag('footer') ? "'Nearby devices can find you.'" : null),
    ('children', '[\n  ${tile.replaceAll('\n', '\n  ')},\n]'),
  ]);
}

Widget _list(BuildContext context, Values v, SetValue set) => Keep<(bool, int)>(
  (true, -1),
  (BuildContext context, (bool, int) now, ValueChanged<(bool, int)> change) {
    final (bool wifi, int at) = now;
    GlassListTile tile(
      int i,
      String title,
      String subtitle,
      IconData icon,
      String state,
    ) => GlassListTile(
      title: title,
      subtitle: v.flag('subtitles') ? subtitle : null,
      leading: v.flag('icons') ? Icon(icon) : null,
      trailing: Text(state),
      selected: at == i,
      showChevron: v.flag('chevrons'),
      onTap: () => change((wifi, i)),
    );
    return _column(<Widget>[
      GlassListSection(
        header: v.flag('header') ? 'Network' : null,
        footer: v.flag('footer') ? 'Nearby devices can find you.' : null,
        children: <Widget>[
          GlassListTile(
            title: 'Wi-Fi',
            subtitle: v.flag('subtitles') ? 'Studio 5G' : null,
            leading: v.flag('icons') ? const Icon(Icons.wifi_rounded) : null,
            trailing: GlassSwitch(
              value: wifi,
              onChanged: (bool to) => change((to, at)),
              semanticsLabel: 'Wi-Fi',
            ),
          ),
          tile(0, 'Bluetooth', '2 devices', Icons.bluetooth_rounded, 'On'),
          tile(1, 'Hotspot', 'For your laptop', Icons.sensors_rounded, 'Off'),
        ],
      ),
    ], width: 310);
  },
);

const ComponentSpec listSpec = ComponentSpec(
  size: Size(320, 230),
  wallpaper: 'ribbon',
  build: _list,
  code: _listCode,
  controls: <Control<Object>>[
    FlagControl('header', 'Header', initial: true),
    FlagControl('footer', 'Footer', initial: true),
    FlagControl('icons', 'Leading icons', initial: true),
    FlagControl('subtitles', 'Subtitles'),
    FlagControl('chevrons', 'Chevrons', initial: true),
  ],
  variants: <Variant>[
    Variant('Settings', <String, Object>{}),
    Variant('Detailed', <String, Object>{'subtitles': true}),
    Variant('Plain', <String, Object>{
      'icons': false,
      'header': false,
      'footer': false,
    }),
  ],
);
