/// Live stages of the bars.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog/look.dart';
import '../controls/controls.dart';
import '../entry.dart';
import 'common.dart';

/// A glyph button on a bar, which is glass already.
Widget _action(IconData icon, String label, VoidCallback onPressed) =>
    GlassPressable(
      onPressed: onPressed,
      semanticsLabel: label,
      child: Icon(icon, size: 20),
    );

/// A line of content on a calm pane.
Widget _row(
  BuildContext context,
  IconData icon,
  String title, [
  String? line,
]) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
  child: Row(
    children: <Widget>[
      Icon(icon, size: 20, color: inkOf(context)),
      const SizedBox(width: 10),
      Expanded(child: say(context, title, size: 14)),
      if (line != null)
        say(context, line, size: 12, weight: FontWeight.w400, dim: 0.85),
    ],
  ),
);

const List<(IconData, String, String)> _albums = <(IconData, String, String)>[
  (Icons.album_rounded, 'Slow Harbour', '11 songs'),
  (Icons.album_rounded, 'Paper Kites', '9 songs'),
  (Icons.album_rounded, 'North Platform', '12 songs'),
  (Icons.album_rounded, 'Quiet Engines', '8 songs'),
  (Icons.album_rounded, 'Saffron Hours', '10 songs'),
];

// Navigation bar

String _barCode(Values v) => dartCall('GlassNavigationBar', <(String, String?)>[
  ('title', "const Text('Library')"),
  (
    'leading',
    v.flag('leading')
        ? "GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back))"
        : null,
  ),
  (
    'trailing',
    v.flag('trailing')
        ? "GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz))"
        : null,
  ),
  ('height', unless(n(v.number('height')), '56', n(v.number('height')))),
  ('borderRadius', unless(n(v.number('radius')), '22', n(v.number('radius')))),
]);

Widget _bar(BuildContext context, Values v, SetValue set) => Center(
  child: SizedBox(
    width: 330,
    child: Keep<bool>(
      false,
      (BuildContext context, bool more, ValueChanged<bool> change) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          GlassNavigationBar(
            title: Text(more ? 'All albums' : 'Library'),
            leading: v.flag('leading')
                ? _action(
                    Icons.arrow_back_ios_new_rounded,
                    'Back',
                    () => change(false),
                  )
                : null,
            trailing: v.flag('trailing')
                ? _action(
                    Icons.more_horiz_rounded,
                    'Show all albums',
                    () => change(!more),
                  )
                : null,
            height: v.number('height'),
            borderRadius: v.number('radius'),
          ),
          const SizedBox(height: 10),
          pane(
            context,
            padding: const EdgeInsets.symmetric(vertical: 4),
            Column(
              children: <Widget>[
                for (final (IconData icon, String a, String b) in _albums.take(
                  more ? 4 : 2,
                ))
                  _row(context, icon, a, b),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
);

const ComponentSpec navigationBarSpec = ComponentSpec(
  size: Size(340, 220),
  wallpaper: 'arcs',
  build: _bar,
  code: _barCode,
  controls: <Control<Object>>[
    FlagControl('leading', 'Way back', initial: true),
    FlagControl('trailing', 'Action', initial: true),
    NumberControl(
      'height',
      'Height',
      initial: 56,
      min: 44,
      max: 72,
      unit: ' px',
    ),
    NumberControl(
      'radius',
      'Corner radius',
      initial: 22,
      min: 8,
      max: 36,
      unit: ' px',
    ),
  ],
  variants: <Variant>[
    Variant('Standard', <String, Object>{}),
    Variant('Title only', <String, Object>{
      'leading': false,
      'trailing': false,
    }),
    Variant('Capsule', <String, Object>{'radius': 36.0}),
    Variant('Compact', <String, Object>{'height': 44.0, 'radius': 14.0}),
  ],
);

// A framed screen for what scrolls: a calm ground under the text.
Widget _screen(
  BuildContext context,
  Widget child, {
  double width = 320,
  double height = 220,
}) => Container(
  width: width,
  height: height,
  clipBehavior: Clip.antiAlias,
  foregroundDecoration: ShapeDecoration(
    shape: SuperellipseBorder(
      radius: 26,
      side: BorderSide(color: inkOf(context).withValues(alpha: 0.22)),
    ),
  ),
  decoration: ShapeDecoration(
    color: AppleTheme.of(
      context,
    ).colors.elevatedBackground.withValues(alpha: 0.72),
    shape: const SuperellipseBorder(radius: 26),
  ),
  child: GlassLayerGroup(child: child),
);

const List<(String, String)> _mail = <(String, String)>[
  ('Mina Okafor', 'The proofs are ready'),
  ('Studio Lumen', 'Your booking on Friday'),
  ('Jon Varga', 'Lunch at the harbour?'),
  ('City Library', 'Two books are due'),
  ('Rhea Sund', 'Photos from the walk'),
  ('Night School', 'The room has changed'),
  ('Orchard Co', 'Your order has left'),
  ('Tomas Leit', 'Draft of the poster'),
  ('Mina Okafor', 'One more thing'),
  ('Rail Desk', 'Platform change today'),
];

Widget _letter(BuildContext context, int i) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
  child: titled(context, _mail[i].$1, _mail[i].$2),
);

// Sliver navigation bar

String _sliverCode(Values v) {
  final String big = n(v.number('expanded'));
  final String small = n(v.number('collapsed'));
  final String bar = dartCall('SliverGlassNavigationBar', <(String, String?)>[
    ('title', "const Text('Inbox')"),
    (
      'trailing',
      v.flag('trailing')
          ? "GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz))"
          : null,
    ),
    ('expandedHeight', unless(big, '104', big)),
    ('collapsedHeight', unless(small, '56', small)),
  ]);
  return dartCall('CustomScrollView', <(String, String?)>[
    (
      'slivers',
      '[\n  ${bar.replaceAll('\n', '\n  ')},\n  SliverList.builder(\n    itemBuilder: (context, i) => Text(\'Message \$i\'),\n  ),\n]',
    ),
  ]);
}

Widget _sliver(BuildContext context, Values v, SetValue set) => Center(
  child: _screen(
    context,
    CustomScrollView(
      primary: false,
      slivers: <Widget>[
        SliverGlassNavigationBar(
          title: const Text('Inbox'),
          trailing: v.flag('trailing')
              ? _action(Icons.more_horiz_rounded, 'More', () {})
              : null,
          expandedHeight: v.number('expanded'),
          collapsedHeight: v.number('collapsed'),
        ),
        SliverList.builder(itemCount: _mail.length, itemBuilder: _letter),
      ],
    ),
  ),
);

const ComponentSpec sliverBarSpec = ComponentSpec(
  size: Size(340, 230),
  wallpaper: 'orbits',
  build: _sliver,
  code: _sliverCode,
  controls: <Control<Object>>[
    NumberControl(
      'expanded',
      'Large height',
      initial: 104,
      min: 72,
      max: 140,
      unit: ' px',
    ),
    NumberControl(
      'collapsed',
      'Small height',
      initial: 56,
      min: 44,
      max: 64,
      unit: ' px',
    ),
    FlagControl('trailing', 'Action', initial: true),
  ],
  variants: <Variant>[
    Variant('Large title', <String, Object>{}),
    Variant('Tall', <String, Object>{'expanded': 140.0}),
    Variant('Compact', <String, Object>{'expanded': 72.0, 'collapsed': 44.0}),
  ],
);

// Toolbar

String _toolbarCode(Values v) {
  final int count = v.number('count').round();
  String item(String icon, String name, String call) =>
      dartCall('GlassToolbarItem', <(String, String?)>[
        ('onPressed', call),
        ('icon', 'const Icon(Icons.$icon)'),
        ('semanticsLabel', "'$name'"),
        ('badge', v.flag('badge') && name == 'Share' ? '3' : null),
        ('sharedBackground', v.flag('bare') && name == 'Back' ? 'false' : null),
      ]).replaceAll('\n', '\n    ');
  const List<(String, String, String)> all = <(String, String, String)>[
    ('ios_share', 'Share', 'share'),
    ('favorite_border', 'Favourite', 'favourite'),
    ('delete_outline', 'Delete', 'delete'),
  ];
  final String middle = <String>[
    for (final (String icon, String name, String call) in all.take(count))
      item(icon, name, call),
  ].join(',\n    ');
  final List<String> children = <String>[
    if (v.flag('back'))
      'GlassToolbarGroup([\n    ${item('arrow_back', 'Back', 'back')},\n  ])',
    v.choice('spacer') == 'flexible'
        ? 'const GlassToolbarSpacer.flexible()'
        : 'const GlassToolbarSpacer.fixed()',
    'GlassToolbarGroup([\n    $middle,\n  ])',
    if (v.flag('done'))
      "const GlassToolbarSpacer.fixed(),\n  GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done'"
          "${v.flag('prominent') ? ', prominent: true' : ''})])",
  ];
  return 'GlassToolbar(\n  children: [\n  ${children.join(',\n  ')},\n  ],\n)';
}

Widget _toolbar(BuildContext context, Values v, SetValue set) {
  final int count = v.number('count').round();
  return Center(
    child: SizedBox(
      width: 340,
      child: Keep<String>('Harbour at dusk', (
        BuildContext context,
        String done,
        ValueChanged<String> tell,
      ) {
        GlassToolbarItem item(IconData icon, String name, String then) =>
            GlassToolbarItem(
              onPressed: () => tell(then),
              icon: Icon(icon),
              semanticsLabel: name,
              badge: v.flag('badge') && name == 'Share' ? 3 : null,
              sharedBackground: !(v.flag('bare') && name == 'Back'),
            );
        final List<GlassToolbarItem> all = <GlassToolbarItem>[
          item(Icons.ios_share_rounded, 'Share', 'Link copied'),
          item(Icons.favorite_rounded, 'Favourite', 'Added to favourites'),
          item(Icons.delete_outline_rounded, 'Delete', 'Moved to the bin'),
        ];
        return Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: <Widget>[
            pane(context, say(context, done, size: 16)),
            GlassToolbar(
              children: <GlassToolbarEntry>[
                if (v.flag('back'))
                  GlassToolbarGroup(<GlassToolbarItem>[
                    item(
                      Icons.arrow_back_ios_new_rounded,
                      'Back',
                      'Back to the album',
                    ),
                  ]),
                v.choice('spacer') == 'flexible'
                    ? const GlassToolbarSpacer.flexible()
                    : const GlassToolbarSpacer.fixed(),
                GlassToolbarGroup(all.sublist(0, count)),
                if (v.flag('done')) ...<GlassToolbarEntry>[
                  const GlassToolbarSpacer.fixed(),
                  GlassToolbarGroup(<GlassToolbarItem>[
                    GlassToolbarItem(
                      onPressed: () => tell('Saved'),
                      label: 'Done',
                      prominent: v.flag('prominent'),
                    ),
                  ]),
                ],
              ],
            ),
          ],
        );
      }),
    ),
  );
}

const ComponentSpec toolbarSpec = ComponentSpec(
  size: Size(350, 140),
  wallpaper: 'ribbon',
  build: _toolbar,
  code: _toolbarCode,
  controls: <Control<Object>>[
    FlagControl('back', 'Back group', initial: true),
    CountControl('count', 'Actions', initial: 2, min: 1, max: 3),
    FlagControl('done', 'Done button', initial: true),
    FlagControl('prominent', 'Done is prominent'),
    FlagControl('badge', 'Badge on Share'),
    FlagControl('bare', 'Back without glass'),
    ChoiceControl(
      'spacer',
      'Space after Back',
      initial: 'flexible',
      options: <String, String>{'flexible': 'Flexible', 'fixed': 'Fixed'},
    ),
  ],
  variants: <Variant>[
    Variant('Photo', <String, Object>{}),
    Variant('Badge and prominent', <String, Object>{
      'badge': true,
      'prominent': true,
    }),
    Variant('Bare way back', <String, Object>{'bare': true}),
    Variant('Actions only', <String, Object>{
      'back': false,
      'done': false,
      'count': 3.0,
    }),
    Variant('Packed', <String, Object>{'spacer': 'fixed'}),
  ],
);

// Button group

const List<(IconData, String, String)> _marks = <(IconData, String, String)>[
  (Icons.format_bold_rounded, 'Bold', 'format_bold'),
  (Icons.format_italic_rounded, 'Italic', 'format_italic'),
  (Icons.format_underlined_rounded, 'Underline', 'format_underlined'),
  (Icons.strikethrough_s_rounded, 'Strike out', 'strikethrough_s'),
  (Icons.link_rounded, 'Link', 'link'),
];

String _buttonGroupCode(Values v) {
  final int count = v.number('count').round();
  final bool off = v.flag('disabled');
  final String items = <String>[
    for (final (int i, (_, String name, String icon))
        in _marks.take(count).indexed)
      dartCall('GlassToolbarItem', <(String, String?)>[
        ('onPressed', off && i == count - 1 ? 'null' : 'toggle'),
        ('icon', 'const Icon(Icons.$icon)'),
        ('semanticsLabel', "'$name'"),
      ]).replaceAll('\n', '\n  '),
  ].join(',\n  ');
  return dartCall('GlassButtonGroup', <(String, String?)>[
    (
      'axis',
      unless(v.choice('axis'), 'horizontal', 'Axis.${v.choice('axis')}'),
    ),
    ('items', '[\n  $items,\n]'),
  ]);
}

Widget _buttonGroup(BuildContext context, Values v, SetValue set) {
  final int count = v.number('count').round();
  final bool standing = v.choice('axis') == 'vertical';
  return Center(
    child: Keep<Set<String>>(const <String>{'Bold'}, (
      BuildContext context,
      Set<String> on,
      ValueChanged<Set<String>> change,
    ) {
      final Widget text = pane(
        context,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        Text(
          'Glass bends light',
          textAlign: TextAlign.center,
          style: AppleTheme.of(context).typography.body.copyWith(
            color: inkOf(context),
            fontSize: 22,
            fontWeight: on.contains('Bold') ? FontWeight.w800 : FontWeight.w400,
            fontStyle: on.contains('Italic') ? FontStyle.italic : null,
            decoration: TextDecoration.combine(<TextDecoration>[
              if (on.contains('Underline')) TextDecoration.underline,
              if (on.contains('Strike out')) TextDecoration.lineThrough,
            ]),
          ),
        ),
      );
      final Widget group = GlassButtonGroup(
        axis: standing ? Axis.vertical : Axis.horizontal,
        items: <GlassToolbarItem>[
          for (final (int i, (IconData icon, String name, _))
              in _marks.take(count).indexed)
            GlassToolbarItem(
              onPressed: v.flag('disabled') && i == count - 1
                  ? null
                  : () => change(
                      on.contains(name)
                          ? on.difference(<String>{name})
                          : <String>{...on, name},
                    ),
              icon: Icon(icon),
              semanticsLabel: name,
            ),
        ],
      );
      return Flex(
        direction: standing ? Axis.horizontal : Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        spacing: 18,
        children: <Widget>[
          if (standing) Flexible(child: text) else text,
          group,
        ],
      );
    }),
  );
}

const ComponentSpec buttonGroupSpec = ComponentSpec(
  size: Size(300, 240),
  wallpaper: 'mercury',
  build: _buttonGroup,
  code: _buttonGroupCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'axis',
      'Direction',
      initial: 'horizontal',
      options: <String, String>{'horizontal': 'Lying', 'vertical': 'Standing'},
    ),
    CountControl('count', 'Buttons', initial: 4, min: 2, max: 5),
    FlagControl('disabled', 'Last one disabled'),
  ],
  variants: <Variant>[
    Variant('Format', <String, Object>{}),
    Variant('Standing', <String, Object>{'axis': 'vertical'}),
    Variant('Pair', <String, Object>{'count': 2.0}),
    Variant('With a disabled one', <String, Object>{
      'count': 5.0,
      'disabled': true,
    }),
  ],
);

// Sidebar and split view

const List<(IconData, String)> _boxes = <(IconData, String)>[
  (Icons.inbox_rounded, 'Inbox'),
  (Icons.send_rounded, 'Sent'),
  (Icons.edit_note_rounded, 'Drafts'),
  (Icons.archive_outlined, 'Archive'),
];

Widget _boxList(BuildContext context, int at, ValueChanged<int> choose) =>
    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 2,
      children: <Widget>[
        for (final (int i, (IconData icon, String name)) in _boxes.indexed)
          GlassPressable(
            onPressed: () => choose(i),
            selected: i == at,
            semanticsLabel: name,
            radius: 12,
            minSize: 36,
            fill: i == at ? inkOf(context).withValues(alpha: 0.16) : null,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: <Widget>[
                Icon(icon, size: 18, color: inkOf(context)),
                const SizedBox(width: 8),
                Expanded(child: say(context, name, size: 14)),
              ],
            ),
          ),
      ],
    );

const List<(String, String)> _letters = <(String, String)>[
  ('Mina Okafor', 'The proofs are ready. Have a look before noon.'),
  ('You, to Jon', 'Yes to lunch. The place by the harbour?'),
  ('Poster, draft 3', 'Dear all, the new dates are below.'),
  ('Rail Desk', 'Your ticket from March is kept here.'),
];

Widget _letterPane(BuildContext context, int at) => pane(
  context,
  padding: const EdgeInsets.all(14),
  Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: <Widget>[
      say(context, _boxes[at].$2, size: 12, dim: 0.85),
      say(context, _letters[at].$1, size: 15, weight: FontWeight.w700),
      say(
        context,
        _letters[at].$2,
        size: 13,
        weight: FontWeight.w400,
        maxLines: 4,
      ),
    ],
  ),
);

String _sidebarCode(Values v) => dartCall('GlassSidebar', <(String, String?)>[
  ('width', n(v.number('width'))),
  ('collapsed', unless(v.flag('collapsed'), false, 'true')),
  ('padding', 'const EdgeInsets.all(${n(v.number('padding'))})'),
  ('borderRadius', n(v.number('radius'))),
  ('child', 'Column(children: rows)'),
]);

Widget _sidebar(BuildContext context, Values v, SetValue set) => Center(
  child: SizedBox(
    width: 340,
    height: 210,
    child: Keep<int>(
      0,
      (BuildContext context, int at, ValueChanged<int> choose) => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GlassSidebar(
            width: v.number('width'),
            collapsed: v.flag('collapsed'),
            padding: EdgeInsets.all(v.number('padding')),
            borderRadius: v.number('radius'),
            child: _boxList(context, at, choose),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 10,
              children: <Widget>[
                pane(
                  context,
                  padding: EdgeInsets.zero,
                  radius: 22,
                  GlassPressable(
                    onPressed: () => set('collapsed', !v.flag('collapsed')),
                    semanticsLabel: v.flag('collapsed')
                        ? 'Show the sidebar'
                        : 'Hide the sidebar',
                    child: Icon(
                      Icons.view_sidebar_outlined,
                      color: inkOf(context),
                    ),
                  ),
                ),
                _letterPane(context, at),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
);

const ComponentSpec sidebarSpec = ComponentSpec(
  size: Size(350, 220),
  wallpaper: 'arcs',
  build: _sidebar,
  code: _sidebarCode,
  controls: <Control<Object>>[
    FlagControl('collapsed', 'Put away'),
    NumberControl(
      'width',
      'Width',
      initial: 160,
      min: 130,
      max: 200,
      unit: ' px',
    ),
    NumberControl(
      'padding',
      'Padding',
      initial: 12,
      min: 6,
      max: 20,
      unit: ' px',
    ),
    NumberControl(
      'radius',
      'Corner radius',
      initial: 22,
      min: 8,
      max: 36,
      unit: ' px',
    ),
  ],
  variants: <Variant>[
    Variant('Open', <String, Object>{}),
    Variant('Put away', <String, Object>{'collapsed': true}),
    Variant('Narrow', <String, Object>{'width': 130.0, 'padding': 6.0}),
  ],
);

String _splitCode(Values v) => dartCall('GlassSplitView', <(String, String?)>[
  ('sidebar', 'Column(children: rows)'),
  ('detail', 'NoteView(note: current)'),
  ('sidebarWidth', n(v.number('width'))),
  ('sidebarCollapsed', unless(v.flag('collapsed'), false, 'true')),
  ('gap', unless(n(v.number('gap')), '16', n(v.number('gap')))),
  ('padding', 'const EdgeInsets.all(${n(v.number('padding'))})'),
]);

Widget _split(BuildContext context, Values v, SetValue set) => Center(
  child: SizedBox(
    width: 360,
    height: 240,
    child: Keep<int>(
      0,
      (BuildContext context, int at, ValueChanged<int> choose) =>
          GlassSplitView(
            sidebarWidth: v.number('width'),
            sidebarCollapsed: v.flag('collapsed'),
            gap: v.number('gap'),
            padding: EdgeInsets.all(v.number('padding')),
            sidebar: _boxList(context, at, choose),
            detail: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: <Widget>[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: pane(
                    context,
                    padding: EdgeInsets.zero,
                    radius: 22,
                    GlassPressable(
                      onPressed: () => set('collapsed', !v.flag('collapsed')),
                      semanticsLabel: v.flag('collapsed')
                          ? 'Show the sidebar'
                          : 'Hide the sidebar',
                      child: Icon(
                        Icons.view_sidebar_outlined,
                        color: inkOf(context),
                      ),
                    ),
                  ),
                ),
                Expanded(child: _letterPane(context, at)),
              ],
            ),
          ),
    ),
  ),
);

const ComponentSpec splitViewSpec = ComponentSpec(
  size: Size(370, 250),
  wallpaper: 'ribbon',
  build: _split,
  code: _splitCode,
  controls: <Control<Object>>[
    FlagControl('collapsed', 'Sidebar put away'),
    NumberControl(
      'width',
      'Sidebar width',
      initial: 150,
      min: 130,
      max: 190,
      unit: ' px',
    ),
    NumberControl('gap', 'Gap', initial: 12, min: 0, max: 24, unit: ' px'),
    NumberControl(
      'padding',
      'Padding',
      initial: 8,
      min: 0,
      max: 16,
      unit: ' px',
    ),
  ],
  variants: <Variant>[
    Variant('Two columns', <String, Object>{}),
    Variant('Detail only', <String, Object>{'collapsed': true}),
    Variant('Flush', <String, Object>{'gap': 0.0, 'padding': 0.0}),
  ],
);

// Scroll edge

String _edgeCode(Values v) => dartCall('GlassScrollEdge', <(String, String?)>[
  ('top', unless(n(v.number('top')), '0', n(v.number('top')))),
  ('bottom', unless(n(v.number('bottom')), '0', n(v.number('bottom')))),
  ('color', v.flag('wash') ? 'const Color(0xFF16161C)' : null),
  ('style', v.choice('style') == 'hard' ? 'GlassScrollEdgeStyle.hard' : null),
  ('child', 'ListView(children: rows)'),
]);

Widget _edge(BuildContext context, Values v, SetValue set) {
  final bool bars = v.flag('bars');
  final Color ground = AppleTheme.of(context).colors.elevatedBackground;
  Widget bar(Widget child) => GlassSurface(
    spec: LookScope.of(context) == null ? GlassOpticalSpec.iosClear : null,
    borderRadius: 22,
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
    child: child,
  );
  return Center(
    child: _screen(
      context,
      height: 230,
      Stack(
        children: <Widget>[
          GlassScrollEdge(
            top: v.number('top'),
            bottom: v.number('bottom'),
            color: v.flag('wash') ? ground : null,
            style: GlassScrollEdgeStyle.values.byName(v.choice('style')),
            child: ListView.builder(
              primary: false,
              padding: const EdgeInsets.symmetric(vertical: 48),
              itemCount: _mail.length,
              itemBuilder: _letter,
            ),
          ),
          if (bars) ...<Widget>[
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: Center(child: bar(say(context, 'Inbox', size: 14))),
            ),
            Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: Center(
                child: bar(say(context, 'Scroll under me', size: 13)),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

const ComponentSpec scrollEdgeSpec = ComponentSpec(
  size: Size(340, 240),
  wallpaper: 'orbits',
  build: _edge,
  code: _edgeCode,
  controls: <Control<Object>>[
    NumberControl(
      'top',
      'Fade at the top',
      initial: 64,
      min: 0,
      max: 100,
      unit: ' px',
    ),
    NumberControl(
      'bottom',
      'Fade at the bottom',
      initial: 64,
      min: 0,
      max: 100,
      unit: ' px',
    ),
    ChoiceControl(
      'style',
      'Style',
      initial: 'soft',
      options: <String, String>{'soft': 'Soft', 'hard': 'Hard'},
    ),
    FlagControl('wash', 'Fade to a colour'),
    FlagControl('bars', 'Floating bars', initial: true),
  ],
  variants: <Variant>[
    Variant('Both edges', <String, Object>{}),
    Variant('Top only', <String, Object>{'bottom': 0.0}),
    Variant('Hard edge', <String, Object>{'style': 'hard'}),
    Variant('To a colour', <String, Object>{'wash': true}),
  ],
);
