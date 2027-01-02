/// Live stages of what comes up over the screen: each shows its open look and opens for real.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog/look.dart';
import '../shell/shell.dart';
import '../controls/controls.dart';
import '../entry.dart';
import 'common.dart';

/// The glass of what comes over the screen, with the look that is tried.
AppleThemeData _overlay(BuildContext context) {
  final AppleThemeData theme = overlayTheme(AppleTheme.of(context).brightness);
  final look = LookScope.of(context);
  return look == null ? theme : lookTheme(theme, look);
}

/// The button on a stage that brings the real thing up.
Widget _opener(String label, void Function(BuildContext context) open) =>
    Builder(
      builder: (BuildContext context) =>
          GlassButton(onPressed: () => open(context), child: Text(label)),
    );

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

// Menus

const List<(String, String, IconData)> _commands = <(String, String, IconData)>[
  ('Copy', 'copy', Icons.copy_rounded),
  ('Share', 'ios_share', Icons.ios_share_rounded),
  ('Rename', 'edit', Icons.edit_rounded),
];

List<GlassMenuItem> _items(Values v, ValueChanged<String> chosen) {
  final bool icons = v.flag('icons');
  final List<GlassMenuItem> first = <GlassMenuItem>[
    for (final (String name, _, IconData icon) in _commands)
      GlassMenuItem(
        label: name,
        icon: icons ? Icon(icon) : null,
        subtitle: v.flag('subtitles') && name == 'Share'
            ? 'A link anyone can open'
            : null,
        onSelected: () => chosen(name),
      ),
    if (v.flag('submenu'))
      GlassMenuItem.submenu(
        label: 'Move to',
        icon: icons ? const Icon(Icons.folder_outlined) : null,
        items: <GlassMenuItem>[
          for (final String folder in const <String>['Albums', 'Archive'])
            GlassMenuItem(label: folder, onSelected: () => chosen(folder)),
        ],
      ),
  ];
  final List<GlassMenuItem> second = <GlassMenuItem>[
    if (v.flag('checks'))
      for (final String view in const <String>['As a grid', 'As a list'])
        GlassMenuItem(
          label: view,
          selected: view == 'As a grid',
          onSelected: () => chosen(view),
        ),
    if (v.flag('destructive'))
      GlassMenuItem(
        label: 'Delete',
        icon: icons ? const Icon(Icons.delete_outline_rounded) : null,
        destructive: true,
        onSelected: () => chosen('Delete'),
      ),
  ];
  if (!v.flag('sections') || second.isEmpty) {
    return <GlassMenuItem>[...first, ...second];
  }
  return <GlassMenuItem>[
    GlassMenuItem.section(title: 'Photo', items: first),
    GlassMenuItem.section(items: second),
  ];
}

String _itemsCode(Values v) {
  String item(
    String name,
    String? icon,
    String call, {
    List<(String, String?)> more = const <(String, String?)>[],
  }) => dartCall('GlassMenuItem', <(String, String?)>[
    ('label', "'$name'"),
    (
      'icon',
      v.flag('icons') && icon != null ? 'const Icon(Icons.$icon)' : null,
    ),
    ...more,
    ('onSelected', call),
  ]);
  String list(List<String> items) =>
      '[\n  ${items.join(',\n').replaceAll('\n', '\n  ')},\n]';
  final List<String> first = <String>[
    item('Copy', 'copy', 'copy'),
    item(
      'Share',
      'ios_share',
      'share',
      more: <(String, String?)>[
        ('subtitle', v.flag('subtitles') ? "'A link anyone can open'" : null),
      ],
    ),
    item('Rename', 'edit', 'rename'),
    if (v.flag('submenu'))
      dartCall('GlassMenuItem.submenu', <(String, String?)>[
        ('label', "'Move to'"),
        ('icon', v.flag('icons') ? 'const Icon(Icons.folder_outlined)' : null),
        ('items', list(<String>[item('Albums', null, 'done')])),
      ]),
  ];
  final List<String> second = <String>[
    if (v.flag('checks'))
      item(
        'As a grid',
        null,
        'done',
        more: <(String, String?)>[('selected', 'true')],
      ),
    if (v.flag('destructive'))
      item(
        'Delete',
        'delete_outline',
        'delete',
        more: <(String, String?)>[('destructive', 'true')],
      ),
  ];
  if (!v.flag('sections') || second.isEmpty) {
    return list(<String>[...first, ...second]);
  }
  return list(<String>[
    dartCall('GlassMenuItem.section', <(String, String?)>[
      ('title', "'Photo'"),
      ('items', list(first)),
    ]),
    dartCall('GlassMenuItem.section', <(String, String?)>[
      ('items', list(second)),
    ]),
  ]);
}

String _menuCode(Values v) => dartCall('GlassMenuButton', <(String, String?)>[
  ('semanticsLabel', "'File actions'"),
  ('menuWidth', unless(n(v.number('width')), '232', n(v.number('width')))),
  ('enabled', unless(v.flag('enabled'), true, 'false')),
  ('items', _itemsCode(v)),
  ('child', 'const Icon(Icons.more_horiz)'),
]);

/// Says what was chosen, on a calm pane.
class _Said extends StatefulWidget {
  const _Said(this.before, this.builder);

  final String before;
  final Widget Function(
    BuildContext context,
    String last,
    ValueChanged<String> say,
  )
  builder;

  @override
  State<_Said> createState() => _SaidState();
}

class _SaidState extends State<_Said> {
  String? _last;

  void _say(String what) {
    if (mounted) setState(() => _last = what);
  }

  @override
  Widget build(BuildContext context) =>
      _column(<Widget>[widget.builder(context, _last ?? widget.before, _say)]);
}

Widget _menu(BuildContext context, Values v, SetValue set) => _Said(
  'Actions',
  (BuildContext context, String last, ValueChanged<String> chosen) => Column(
    spacing: 8,
    children: <Widget>[
      GlassMenuButton(
        semanticsLabel: 'File actions',
        menuWidth: v.number('width'),
        enabled: v.flag('enabled'),
        items: _items(v, (String name) => chosen('$name chosen')),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: <Widget>[const Icon(Icons.more_horiz_rounded), Text(last)],
        ),
      ),
      GlassContextMenu(
        width: v.number('width'),
        items: _items(v, (String name) => chosen('$name chosen')),
      ),
    ],
  ),
);

const List<Control<Object>> _menuControls = <Control<Object>>[
  NumberControl(
    'width',
    'Menu width',
    initial: 232,
    min: 180,
    max: 290,
    unit: ' px',
  ),
  FlagControl('icons', 'Icons', initial: true),
  FlagControl('destructive', 'Destructive item', initial: true),
  FlagControl('sections', 'Sections'),
  FlagControl('submenu', 'Submenu'),
  FlagControl('checks', 'Check marks'),
  FlagControl('subtitles', 'Subtitles'),
];

const ComponentSpec menuButtonSpec = ComponentSpec(
  size: Size(290, 250),
  wallpaper: 'arcs',
  build: _menu,
  code: _menuCode,
  controls: <Control<Object>>[
    ..._menuControls,
    FlagControl('enabled', 'Enabled', initial: true),
  ],
  variants: <Variant>[
    Variant('File menu', <String, Object>{}),
    Variant('Sections and checks', <String, Object>{
      'sections': true,
      'checks': true,
    }),
    Variant('Submenu', <String, Object>{'submenu': true, 'subtitles': true}),
    Variant('Words only', <String, Object>{'icons': false}),
    Variant('Disabled', <String, Object>{'enabled': false}),
  ],
);

String _contextCode(Values v) =>
    dartCall('GlassContextMenu', <(String, String?)>[
      ('width', unless(n(v.number('width')), '232', n(v.number('width')))),
      (
        'borderRadius',
        unless(n(v.number('radius')), '18', n(v.number('radius'))),
      ),
      ('items', _itemsCode(v)),
    ]);

/// The panel where the press was, over the screen.
void _menuAt(
  BuildContext context,
  Offset at,
  Values v,
  ValueChanged<String> chosen,
) {
  final AppleThemeData theme = AppleTheme.of(context);
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss menu',
    barrierColor: const Color(0x00000000),
    transitionDuration: Duration.zero,
    pageBuilder: (BuildContext menu, _, _) {
      final Size screen = MediaQuery.sizeOf(menu);
      final double width = v.number('width');
      return AppleTheme(
        data: theme,
        child: Stack(
          children: <Widget>[
            Positioned(
              left: at.dx.clamp(8, screen.width - width - 8),
              top: at.dy.clamp(8, screen.height - 220),
              child: Material(
                type: MaterialType.transparency,
                child: GlassContextMenu(
                  width: width,
                  borderRadius: v.number('radius'),
                  items: _items(v, (String name) {
                    Navigator.of(menu).pop();
                    chosen(name);
                  }),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _context(BuildContext context, Values v, SetValue set) => _Said(
  'Hold or right-click',
  (BuildContext context, String last, ValueChanged<String> chosen) {
    void open(Offset at) =>
        _menuAt(context, at, v, (String name) => chosen('$name chosen'));
    return Column(
      spacing: 8,
      children: <Widget>[
        Semantics(
          button: true,
          label: 'Photo of a harbour. Opens its menu',
          child: GestureDetector(
            onTapUp: (TapUpDetails d) => open(d.globalPosition),
            onSecondaryTapUp: (TapUpDetails d) => open(d.globalPosition),
            onLongPressStart: (LongPressStartDetails d) =>
                open(d.globalPosition),
            child: Container(
              width: 232,
              height: 64,
              decoration: const ShapeDecoration(
                gradient: LinearGradient(
                  colors: <Color>[Color(0xFF0B4F8A), Color(0xFFF97316)],
                ),
                shape: SuperellipseBorder(radius: 20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 12,
                children: <Widget>[
                  const Icon(
                    Icons.sailing_rounded,
                    size: 32,
                    color: Colors.white,
                  ),
                  Flexible(child: pane(context, say(context, last, size: 13))),
                ],
              ),
            ),
          ),
        ),
        GlassContextMenu(
          width: v.number('width'),
          borderRadius: v.number('radius'),
          items: _items(v, (String name) => chosen('$name chosen')),
        ),
      ],
    );
  },
);

const ComponentSpec contextMenuSpec = ComponentSpec(
  size: Size(290, 260),
  wallpaper: 'orbits',
  build: _context,
  code: _contextCode,
  controls: <Control<Object>>[
    ..._menuControls,
    NumberControl(
      'radius',
      'Corner radius',
      initial: 18,
      min: 8,
      max: 32,
      unit: ' px',
    ),
  ],
  variants: <Variant>[
    Variant('With icons', <String, Object>{}),
    Variant('Sections and checks', <String, Object>{
      'sections': true,
      'checks': true,
    }),
    Variant('Submenu', <String, Object>{'submenu': true, 'subtitles': true}),
    Variant('Round and wide', <String, Object>{'radius': 32.0, 'width': 280.0}),
  ],
);

// Popover

String _popoverCode(Values v) {
  final String show = dartCall('showGlassPopover<void>', <(String, String?)>[
    ('context', 'context'),
    ('maxWidth', n(v.number('width'))),
    ('padding', 'const EdgeInsets.all(${n(v.number('padding'))})'),
    ('barrierDismissible', unless(v.flag('dismissible'), true, 'false')),
    ('builder', "(context) => const Text('48 of 64 GB are used.')"),
  ]);
  return 'await $show;';
}

Widget _storage(BuildContext context, {VoidCallback? close}) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 8,
  children: <Widget>[
    titled(context, 'Storage', '48 of 64 GB are used.'),
    const GlassProgress.linear(value: 0.75, semanticsLabel: 'Storage used'),
    say(context, 'Photos 31 GB, music 12 GB', size: 13, dim: 0.85),
    if (close != null)
      GlassPressable(
        onPressed: close,
        semanticsLabel: 'Close',
        child: say(context, 'Close'),
      ),
  ],
);

Widget _popover(BuildContext context, Values v, SetValue set) =>
    _column(<Widget>[
      _opener(
        'Storage',
        (BuildContext at) => showGlassPopover<void>(
          context: at,
          maxWidth: v.number('width'),
          padding: EdgeInsets.all(v.number('padding')),
          barrierDismissible: v.flag('dismissible'),
          builder: (BuildContext popover) => _storage(
            popover,
            close: v.flag('dismissible')
                ? null
                : () => Navigator.of(popover).pop(),
          ),
        ),
      ),
      GlassPopover(
        maxWidth: v.number('width'),
        padding: EdgeInsets.all(v.number('padding')),
        child: _storage(context),
      ),
    ], width: 340);

const ComponentSpec popoverSpec = ComponentSpec(
  size: Size(340, 230),
  wallpaper: 'grid',
  build: _popover,
  code: _popoverCode,
  controls: <Control<Object>>[
    NumberControl(
      'width',
      'Largest width',
      initial: 260,
      min: 220,
      max: 340,
      unit: ' px',
    ),
    NumberControl(
      'padding',
      'Padding',
      initial: 16,
      min: 8,
      max: 28,
      unit: ' px',
    ),
    FlagControl('dismissible', 'A tap outside closes', initial: true),
  ],
  variants: <Variant>[
    Variant('Detail', <String, Object>{}),
    Variant('Roomy', <String, Object>{'padding': 28.0, 'width': 320.0}),
    Variant('Stays open', <String, Object>{'dismissible': false}),
  ],
);

// Sheet

String _sheetCode(Values v) {
  final double dim = v.number('dim');
  final String colour = dartColour(Color.fromRGBO(0, 0, 0, dim));
  final String show = dartCall('showGlassSheet<void>', <(String, String?)>[
    ('context', 'context'),
    (
      'desktopMaxWidth',
      unless(n(v.number('width')), '520', n(v.number('width'))),
    ),
    ('barrierDismissible', unless(v.flag('dismissible'), true, 'false')),
    ('barrierColor', 'const $colour'),
    (
      'detents',
      switch (v.choice('detents')) {
        'two' => 'const [GlassSheetDetent.medium, GlassSheetDetent.large]',
        'height' => 'const [GlassSheetDetent.height(360)]',
        _ => null,
      },
    ),
    ('builder', '(context) => const PlaylistPicker()'),
  ]);
  return 'await $show;';
}

const List<(IconData, String)> _lists = <(IconData, String)>[
  (Icons.favorite_rounded, 'Favourites'),
  (Icons.directions_run_rounded, 'Morning run'),
  (Icons.bedtime_rounded, 'Late evening'),
];

class _Playlists extends StatefulWidget {
  const _Playlists({required this.done});

  final VoidCallback done;

  @override
  State<_Playlists> createState() => _PlaylistsState();
}

class _PlaylistsState extends State<_Playlists> {
  int _at = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 4,
    children: <Widget>[
      Center(child: say(context, 'Add to a playlist', size: 17)),
      for (final (int i, (IconData icon, String name)) in _lists.indexed)
        GlassPressable(
          onPressed: () => setState(() => _at = i),
          selected: i == _at,
          semanticsLabel: name,
          radius: 14,
          minSize: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            spacing: 12,
            children: <Widget>[
              Icon(icon, size: 20, color: inkOf(context)),
              Expanded(child: say(context, name, size: 14)),
              if (i == _at)
                Icon(Icons.check_rounded, size: 20, color: inkOf(context)),
            ],
          ),
        ),
      GlassPressable(
        onPressed: widget.done,
        semanticsLabel: 'Done',
        fill: const Color(0xFF0066D6),
        child: const Text(
          'Done',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}

Widget _sheet(BuildContext context, Values v, SetValue set) => Center(
  child: Stack(
    clipBehavior: Clip.none,
    children: <Widget>[
      // The dimming of the whole stage behind, as it is once open. The stage clips it.
      Positioned(
        left: -2000,
        right: -2000,
        top: -2000,
        bottom: -2000,
        child: IgnorePointer(
          child: ColoredBox(color: Color.fromRGBO(0, 0, 0, v.number('dim'))),
        ),
      ),
      SizedBox(
        width: 340,
        height: 322,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            _opener(
              'Open the sheet',
              (BuildContext at) => showGlassSheet<void>(
                context: at,
                desktopMaxWidth: v.number('width'),
                barrierDismissible: v.flag('dismissible'),
                barrierColor: Color.fromRGBO(0, 0, 0, v.number('dim')),
                detents: switch (v.choice('detents')) {
                  'two' => const <GlassSheetDetent>[
                    GlassSheetDetent.medium,
                    GlassSheetDetent.large,
                  ],
                  'height' => const <GlassSheetDetent>[
                    GlassSheetDetent.height(360),
                  ],
                  _ => null,
                },
                builder: (BuildContext sheet) =>
                    _Playlists(done: () => Navigator.of(sheet).pop()),
              ),
            ),
            SizedBox(
              // The same share of the frame as the sheet has of a wide screen.
              width: 220 + (v.number('width') - 320) / 320 * 104,
              child: AppleTheme(
                data: _overlay(context),
                child: GlassSheet(child: _Playlists(done: () {})),
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);

const ComponentSpec sheetSpec = ComponentSpec(
  size: Size(340, 322),
  wallpaper: 'mercury',
  build: _sheet,
  code: _sheetCode,
  controls: <Control<Object>>[
    NumberControl(
      'width',
      'Width on a wide screen',
      initial: 520,
      min: 320,
      max: 640,
      unit: ' px',
    ),
    NumberControl('dim', 'Dimming', initial: 0.45, min: 0, max: 0.7, digits: 2),
    FlagControl('dismissible', 'A tap outside closes', initial: true),
    ChoiceControl(
      'detents',
      'Heights it rests at',
      initial: 'fit',
      options: <String, String>{
        'fit': 'Its content',
        'two': 'Half and full',
        'height': '360 px',
      },
    ),
  ],
  variants: <Variant>[
    Variant('Standard', <String, Object>{}),
    Variant('Half and full', <String, Object>{'detents': 'two'}),
    Variant('Narrow', <String, Object>{'width': 360.0}),
    Variant('No dimming', <String, Object>{'dim': 0.0}),
    Variant('Must answer', <String, Object>{'dismissible': false, 'dim': 0.6}),
  ],
);

// Alert and action sheet

List<GlassAlertAction<String>> _answers(Values v) => <GlassAlertAction<String>>[
  const GlassAlertAction<String>(
    label: 'Cancel',
    value: 'Cancelled',
    role: GlassActionRole.cancel,
  ),
  if (v.flag('third'))
    const GlassAlertAction<String>(label: 'Later', value: 'Asked again later'),
  GlassAlertAction<String>(
    label: v.flag('destructive') ? 'Delete' : 'Allow',
    value: v.flag('destructive') ? 'Deleted' : 'Allowed',
    role: v.flag('destructive')
        ? GlassActionRole.destructive
        : GlassActionRole.normal,
    isDefault: !v.flag('destructive'),
  ),
];

String _title(Values v) =>
    v.flag('destructive') ? 'Delete this album?' : 'Allow notifications?';

String _message(Values v) => v.flag('destructive')
    ? 'Its 24 photos go with it.'
    : 'Only when a friend shares a photo.';

String _alertCode(Values v) {
  final bool destructive = v.flag('destructive');
  String action(List<(String, String?)> arguments) =>
      dartCall('GlassAlertAction', arguments).replaceAll('\n', '\n    ');
  final String actions = <String>[
    action(<(String, String?)>[
      ('label', "'Cancel'"),
      ('value', 'false'),
      ('role', 'GlassActionRole.cancel'),
    ]),
    if (v.flag('third')) action(<(String, String?)>[('label', "'Later'")]),
    action(<(String, String?)>[
      ('label', destructive ? "'Delete'" : "'Allow'"),
      ('value', 'true'),
      ('role', destructive ? 'GlassActionRole.destructive' : null),
      ('isDefault', destructive ? null : 'true'),
    ]),
  ].join(',\n    ');
  final String show = dartCall('showGlassAlert<bool>', <(String, String?)>[
    ('context', 'context'),
    ('title', "'${_title(v)}'"),
    ('message', v.flag('message') ? "'${_message(v)}'" : null),
    ('actions', 'const [\n    $actions,\n  ]'),
  ]);
  return 'final bool? answer = await $show;';
}

/// An alert on the stage and a button that brings up the real one; the button says what
/// was answered last, so that it costs no room.
Widget _answering(
  String label,
  Widget Function(BuildContext context, ValueChanged<String> done) panel,
  Future<String?> Function(BuildContext context) ask,
) => Keep<String?>(null, (
  BuildContext context,
  String? last,
  ValueChanged<String?> done,
) {
  return _column(<Widget>[
    panel(context, done),
    _opener(last == null ? label : '$last. Show again', (
      BuildContext at,
    ) async {
      final String? answer = await ask(at);
      if (answer != null && at.mounted) done(answer);
    }),
  ]);
});

Widget _alert(BuildContext context, Values v, SetValue set) => _answering(
  'Show the alert',
  (BuildContext context, ValueChanged<String> done) => GlassAlert<String>(
    title: _title(v),
    message: v.flag('message') ? _message(v) : null,
    actions: _answers(v),
    onSelected: (GlassAlertAction<String>? a) => done(a?.value ?? 'Closed'),
  ),
  (BuildContext at) => showGlassAlert<String>(
    context: at,
    title: _title(v),
    message: v.flag('message') ? _message(v) : null,
    actions: _answers(v),
  ),
);

const ComponentSpec alertSpec = ComponentSpec(
  size: Size(310, 225),
  wallpaper: 'ribbon',
  build: _alert,
  code: _alertCode,
  controls: <Control<Object>>[
    FlagControl('message', 'Message', initial: true),
    FlagControl('destructive', 'Destructive'),
    FlagControl('third', 'Third button'),
  ],
  variants: <Variant>[
    Variant('Permission', <String, Object>{}),
    Variant('Delete', <String, Object>{'destructive': true}),
    Variant('Three answers', <String, Object>{'third': true}),
    Variant('Title only', <String, Object>{'message': false}),
  ],
);

List<GlassAlertAction<String>> _choices(Values v) {
  final int count = v.number('count').round();
  return <GlassAlertAction<String>>[
    if (count > 1)
      const GlassAlertAction<String>(label: 'Share', value: 'Shared'),
    const GlassAlertAction<String>(label: 'Duplicate', value: 'Duplicated'),
    if (v.flag('destructive'))
      const GlassAlertAction<String>(
        label: 'Delete photo',
        value: 'Deleted',
        role: GlassActionRole.destructive,
      ),
  ];
}

String _actionsCode(Values v) {
  String action(String label, String call, {bool destructive = false}) =>
      dartCall('GlassAlertAction', <(String, String?)>[
        ('label', "'$label'"),
        ('role', destructive ? 'GlassActionRole.destructive' : null),
        ('onPressed', call),
      ]).replaceAll('\n', '\n    ');
  final String actions = <String>[
    if (v.number('count').round() > 1) action('Share', 'share'),
    action('Duplicate', 'duplicate'),
    if (v.flag('destructive'))
      action('Delete photo', 'delete', destructive: true),
  ].join(',\n    ');
  final String cancel = v.choice('cancel');
  final String show =
      dartCall('showGlassActionSheet<void>', <(String, String?)>[
        ('context', 'context'),
        ('title', v.flag('title') ? "'This photo'" : null),
        ('actions', '[\n    $actions,\n  ]'),
        ('cancelLabel', unless(cancel, 'Cancel', "'$cancel'")),
      ]);
  return 'await $show;';
}

Widget _actions(BuildContext context, Values v, SetValue set) => _answering(
  'Show the actions',
  (BuildContext context, ValueChanged<String> done) => GlassAlert<String>(
    title: v.flag('title') ? 'This photo' : null,
    stacked: true,
    actions: <GlassAlertAction<String>>[
      ..._choices(v),
      GlassAlertAction<String>(
        label: v.choice('cancel'),
        value: 'Cancelled',
        role: GlassActionRole.cancel,
      ),
    ],
    onSelected: (GlassAlertAction<String>? a) => done(a?.value ?? 'Closed'),
  ),
  (BuildContext at) => showGlassActionSheet<String>(
    context: at,
    title: v.flag('title') ? 'This photo' : null,
    actions: _choices(v),
    cancelLabel: v.choice('cancel'),
  ),
);

const ComponentSpec actionSheetSpec = ComponentSpec(
  size: Size(310, 300),
  wallpaper: 'arcs',
  build: _actions,
  code: _actionsCode,
  controls: <Control<Object>>[
    FlagControl('title', 'Title', initial: true),
    CountControl('count', 'Safe choices', initial: 2, min: 1, max: 2),
    FlagControl('destructive', 'Destructive choice', initial: true),
    ChoiceControl(
      'cancel',
      'Way out says',
      initial: 'Cancel',
      options: <String, String>{'Cancel': 'Cancel', 'Keep it': 'Keep it'},
    ),
  ],
  variants: <Variant>[
    Variant('Photo', <String, Object>{}),
    Variant('Safe only', <String, Object>{'destructive': false}),
    Variant('No title', <String, Object>{'title': false}),
  ],
);

// Toast

const Map<String, String> _notes = <String, String>{
  'archive': 'Moved to Archive',
  'saved': 'Saved to Photos',
  'sent': 'Message sent',
};

String _toastCode(Values v) =>
    '${dartCall('showGlassToast', <(String, String?)>[('context', 'context'), ('message', "'${_notes[v.choice('note')]}'"), ('icon', v.flag('icon') ? 'const Icon(Icons.archive_outlined)' : null), ('actionLabel', v.flag('action') ? "'Undo'" : null), ('onAction', v.flag('action') ? 'undo' : null), ('duration', unless(n(v.number('seconds')), '3', 'const Duration(seconds: ${n(v.number('seconds'))})'))])};';

Widget _toast(BuildContext context, Values v, SetValue set) => _Said(
  'Nothing undone yet',
  (BuildContext context, String last, ValueChanged<String> done) => Column(
    spacing: 16,
    children: <Widget>[
      GlassToast(
        message: _notes[v.choice('note')]!,
        icon: v.flag('icon') ? const Icon(Icons.archive_outlined) : null,
        actionLabel: v.flag('action') ? 'Undo' : null,
        onAction: v.flag('action') ? () => done('Undone') : null,
      ),
      pane(
        context,
        say(context, '$last. Stays ${v.number('seconds').round()} s', size: 12),
      ),
      _opener(
        'Show the toast',
        (BuildContext at) => showGlassToast(
          context: at,
          message: _notes[v.choice('note')]!,
          icon: v.flag('icon') ? const Icon(Icons.archive_outlined) : null,
          actionLabel: v.flag('action') ? 'Undo' : null,
          onAction: v.flag('action') ? () => done('Undone') : null,
          duration: Duration(seconds: v.number('seconds').round()),
        ),
      ),
    ],
  ),
);

const ComponentSpec toastSpec = ComponentSpec(
  size: Size(310, 220),
  wallpaper: 'orbits',
  build: _toast,
  code: _toastCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'note',
      'Message',
      initial: 'archive',
      options: <String, String>{
        'archive': 'Archive',
        'saved': 'Saved',
        'sent': 'Sent',
      },
    ),
    FlagControl('icon', 'Icon', initial: true),
    FlagControl('action', 'Undo action', initial: true),
    CountControl('seconds', 'Seconds on screen', initial: 3, min: 1, max: 8),
  ],
  variants: <Variant>[
    Variant('With undo', <String, Object>{}),
    Variant('Note only', <String, Object>{'action': false, 'note': 'saved'}),
    Variant('Bare', <String, Object>{'action': false, 'icon': false}),
    Variant('Long', <String, Object>{'seconds': 8.0}),
  ],
);
