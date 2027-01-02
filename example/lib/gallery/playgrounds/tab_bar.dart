import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controls/controls.dart';

const List<(String, IconData, IconData)> _tabs = <(String, IconData, IconData)>[
  ('Listen', Icons.play_circle_outline_rounded, Icons.play_circle_rounded),
  ('Browse', Icons.grid_view_outlined, Icons.grid_view_rounded),
  ('Radio', Icons.sensors_rounded, Icons.sensors_rounded),
  ('Library', Icons.library_music_outlined, Icons.library_music_rounded),
  ('Profile', Icons.person_outline_rounded, Icons.person_rounded),
];

String _code(Values v) {
  final int count = v.number('count').round();
  final String items = <String>[
    for (int i = 0; i < count; i++)
      "    GlassTabItem(label: '${_tabs[i].$1}', icon: Icon(Icons.circle)"
          "${v.flag('badges') && i == 1 ? ', badge: 3' : ''}"
          "${v.flag('badges') && i == 2 ? ", badgeLabel: 'New'" : ''}),",
  ].join('\n');
  return dartCall('GlassTabBar', <(String, String?)>[
    ('items', 'const [\n$items\n  ]'),
    ('currentIndex', 'index'),
    ('onTap', '(i) => setState(() => index = i)'),
    ('minimized', v.flag('minimized') ? 'true' : null),
    (
      'searchIcon',
      v.choice('search') == 'button' ? 'const Icon(Icons.search)' : null,
    ),
    ('onSearchTap', v.choice('search') == 'button' ? 'openSearch' : null),
    (
      'search',
      v.choice('search') == 'tab'
          ? 'GlassTabSearch(active: open, onActiveChanged: (v) => setState(() => open = v))'
          : null,
    ),
    (
      'accessory',
      v.flag('accessory') ? "const Text('Slow Tide, Mira Vale')" : null,
    ),
  ]);
}

Widget _build(BuildContext context, Values v, SetValue set) {
  final int count = v.number('count').round();
  final int index = v.number('index').round().clamp(0, count - 1);
  final AppleThemeData theme = AppleTheme.of(context);
  final Color ink = theme.colors.label;
  return Align(
    alignment: Alignment.bottomCenter,
    child: GlassTabBar(
      items: <GlassTabItem>[
        for (final (String label, IconData icon, IconData on) in _tabs.take(
          count,
        ))
          GlassTabItem(
            label: label,
            icon: Icon(icon),
            activeIcon: Icon(on),
            badge: v.flag('badges') && label == 'Browse' ? 3 : null,
            badgeLabel: v.flag('badges') && label == 'Radio' ? 'New' : null,
          ),
      ],
      currentIndex: index,
      onTap: (int i) => set('index', i.toDouble()),
      minimized: v.flag('minimized'),
      searchIcon: v.choice('search') == 'button'
          ? const Icon(Icons.search_rounded)
          : null,
      onSearchTap: v.choice('search') == 'button' ? () {} : null,
      search: v.choice('search') == 'tab'
          ? GlassTabSearch(
              active: v.flag('searching'),
              onActiveChanged: (bool to) => set('searching', to),
            )
          : null,
      accessory: v.flag('accessory')
          ? Padding(
              padding: const EdgeInsets.only(left: 18, right: 4),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Slow Tide, Mira Vale',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.footnote.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  GlassPressable(
                    onPressed: () {},
                    semanticsLabel: 'Play',
                    child: Icon(Icons.play_arrow_rounded, color: ink),
                  ),
                ],
              ),
            )
          : null,
    ),
  );
}

const ComponentSpec tabBarSpec = ComponentSpec(
  size: Size(380, 124),
  wallpaper: 'arcs',
  build: _build,
  code: _code,
  controls: <Control<Object>>[
    CountControl('count', 'Tabs', initial: 3, min: 2, max: 5),
    CountControl('index', 'Current tab', initial: 0, min: 0, max: 4),
    ChoiceControl(
      'search',
      'Search',
      initial: 'button',
      options: <String, String>{
        'none': 'None',
        'button': 'Button',
        'tab': 'Tab',
      },
    ),
    FlagControl('searching', 'Searching, with a search tab'),
    FlagControl('badges', 'Badges'),
    FlagControl('accessory', 'Accessory'),
    FlagControl('minimized', 'Minimized'),
  ],
  variants: <Variant>[
    Variant('Tabs and search', <String, Object>{}),
    Variant('Badges', <String, Object>{'badges': true}),
    Variant('Searching', <String, Object>{'search': 'tab', 'searching': true}),
    Variant('Mini player', <String, Object>{'accessory': true}),
    Variant('Minimized', <String, Object>{
      'minimized': true,
      'accessory': true,
    }),
  ],
);
