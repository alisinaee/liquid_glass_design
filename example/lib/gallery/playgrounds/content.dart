/// Live stages of content: the gauge, the disclosure group, the editor and the password
/// field, the empty state and the row actions.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controls/controls.dart';
import 'common.dart';

// Gauge

const List<Color> _warm = <Color>[
  Color(0xFF30D158),
  Color(0xFFFFD60A),
  Color(0xFFFF453A),
];

String _gaugeCode(Values v) {
  final bool ring = v.choice('style') == 'ring';
  final bool ends = v.flag('ends');
  final double thickness = v.number('thickness');
  return dartCall(
    'const GlassGauge.${ring ? 'circular' : 'linear'}',
    <(String, String?)>[
      ('value', n(v.number('value'), 2)),
      ('label', "'Battery'"),
      (
        'gradient',
        v.flag('gradient')
            ? '[Color(0xFF30D158), Color(0xFFFFD60A), Color(0xFFFF453A)]'
            : null,
      ),
      ('minLabel', ends ? "'0'" : null),
      ('maxLabel', ends ? "'100'" : null),
      ('thickness', unless(n(thickness), ring ? '8' : '10', n(thickness))),
    ],
  );
}

Widget _gauge(BuildContext context, Values v, SetValue set) {
  final bool ring = v.choice('style') == 'ring';
  final List<Color>? gradient = v.flag('gradient') ? _warm : null;
  final String? low = v.flag('ends') ? '0' : null;
  final String? high = v.flag('ends') ? '100' : null;
  return Center(
    child: GlassCard(
      padding: const EdgeInsets.all(22),
      child: ring
          ? GlassGauge.circular(
              value: v.number('value'),
              label: 'Battery',
              gradient: gradient,
              minLabel: low,
              maxLabel: high,
              thickness: v.number('thickness'),
              size: 116,
            )
          : SizedBox(
              width: 230,
              child: GlassGauge.linear(
                value: v.number('value'),
                label: 'Battery',
                gradient: gradient,
                minLabel: low,
                maxLabel: high,
                thickness: v.number('thickness'),
              ),
            ),
    ),
  );
}

const ComponentSpec gaugeSpec = ComponentSpec(
  size: Size(290, 200),
  wallpaper: 'orbits',
  build: _gauge,
  code: _gaugeCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'style',
      'Style',
      initial: 'ring',
      options: <String, String>{'ring': 'Ring', 'bar': 'Bar'},
    ),
    NumberControl('value', 'Value', initial: 0.72, min: 0, max: 1, digits: 2),
    NumberControl(
      'thickness',
      'Thickness',
      initial: 10,
      min: 4,
      max: 16,
      unit: ' px',
    ),
    FlagControl('gradient', 'Gradient'),
    FlagControl('ends', 'End labels'),
  ],
  variants: <Variant>[
    Variant('Ring', <String, Object>{}),
    Variant('Gradient ring', <String, Object>{'gradient': true, 'ends': true}),
    Variant('Bar', <String, Object>{'style': 'bar'}),
    Variant('Gradient bar', <String, Object>{
      'style': 'bar',
      'gradient': true,
      'ends': true,
      'value': 0.4,
    }),
  ],
);

// Disclosure group

const List<String> _network = <String>[
  'Proxy: off',
  'DNS: automatic',
  'IPv6: on',
  'Private address',
];

String _disclosureCode(Values v) {
  final String rows = <String>[
    for (final String r in _network.take(v.number('count').round()))
      "Text('$r')",
  ].join(', ');
  return dartCall('GlassDisclosureGroup', <(String, String?)>[
    ('title', "'Advanced'"),
    ('leading', v.flag('icon') ? 'const Icon(Icons.tune)' : null),
    ('expanded', 'open'),
    ('onExpansionChanged', '(v) => setState(() => open = v)'),
    ('children', 'const [$rows]'),
  ]);
}

Widget _disclosure(BuildContext context, Values v, SetValue set) => Center(
  child: SizedBox(
    width: 300,
    child: GlassDisclosureGroup(
      title: 'Advanced',
      leading: v.flag('icon') ? const Icon(Icons.tune_rounded) : null,
      expanded: v.flag('open'),
      onExpansionChanged: (bool to) => set('open', to),
      children: <Widget>[
        for (final String r in _network.take(v.number('count').round()))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Text(r),
          ),
      ],
    ),
  ),
);

const ComponentSpec disclosureSpec = ComponentSpec(
  size: Size(310, 220),
  wallpaper: 'grid',
  build: _disclosure,
  code: _disclosureCode,
  controls: <Control<Object>>[
    FlagControl('open', 'Open', initial: true),
    FlagControl('icon', 'Icon', initial: true),
    CountControl('count', 'Rows', initial: 3, min: 1, max: 4),
  ],
  variants: <Variant>[
    Variant('Open', <String, Object>{}),
    Variant('Closed', <String, Object>{'open': false}),
    Variant('Words only', <String, Object>{'icon': false}),
    Variant('Four rows', <String, Object>{'count': 4.0}),
  ],
);

// Text editor and password field

/// A text field's controller with [text] in it, made again when [text] changes.
class _Typed extends StatefulWidget {
  _Typed(this.text, this.builder) : super(key: ValueKey<String>(text));

  final String text;
  final Widget Function(TextEditingController controller) builder;

  @override
  State<_Typed> createState() => _TypedState();
}

class _TypedState extends State<_Typed> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}

const String _note = 'Meet at the north pier.\nBring the blue folder.';

String _editorCode(Values v) {
  final int lines = v.number('lines').round();
  return dartCall('const GlassTextEditor', <(String, String?)>[
    ('placeholder', "'Write a note'"),
    ('minLines', unless('$lines', '4', '$lines')),
    ('errorText', v.flag('error') ? "'Write something first.'" : null),
    ('enabled', unless(v.flag('enabled'), true, 'false')),
  ]);
}

Widget _editor(BuildContext context, Values v, SetValue set) => Center(
  child: SizedBox(
    width: 310,
    child: _Typed(
      v.flag('filled') ? _note : '',
      (TextEditingController c) => GlassTextEditor(
        controller: c,
        placeholder: 'Write a note',
        semanticsLabel: 'Note',
        minLines: v.number('lines').round(),
        errorText: v.flag('error') ? 'Write something first.' : null,
        enabled: v.flag('enabled'),
      ),
    ),
  ),
);

const ComponentSpec textEditorSpec = ComponentSpec(
  size: Size(320, 210),
  wallpaper: 'ribbon',
  build: _editor,
  code: _editorCode,
  controls: <Control<Object>>[
    CountControl('lines', 'Lines at least', initial: 4, min: 2, max: 6),
    FlagControl('filled', 'With text', initial: true),
    FlagControl('error', 'Error'),
    FlagControl('enabled', 'Enabled', initial: true),
  ],
  variants: <Variant>[
    Variant('A note', <String, Object>{}),
    Variant('Empty', <String, Object>{'filled': false}),
    Variant('With an error', <String, Object>{'error': true, 'filled': false}),
    Variant('Disabled', <String, Object>{'enabled': false}),
  ],
);

String _secureCode(Values v) =>
    dartCall('const GlassSecureField', <(String, String?)>[
      ('placeholder', "'Password'"),
      ('errorText', v.flag('error') ? "'Too short.'" : null),
      ('revealable', unless(v.flag('reveal'), true, 'false')),
      ('enabled', unless(v.flag('enabled'), true, 'false')),
    ]);

Widget _secure(BuildContext context, Values v, SetValue set) => Center(
  child: SizedBox(
    width: 290,
    child: _Typed(
      v.flag('filled') ? 'harbour-lights' : '',
      (TextEditingController c) => GlassSecureField(
        controller: c,
        placeholder: 'Password',
        errorText: v.flag('error') ? 'Too short.' : null,
        revealable: v.flag('reveal'),
        enabled: v.flag('enabled'),
      ),
    ),
  ),
);

const ComponentSpec secureFieldSpec = ComponentSpec(
  size: Size(300, 100),
  wallpaper: 'arcs',
  build: _secure,
  code: _secureCode,
  controls: <Control<Object>>[
    FlagControl('filled', 'With text', initial: true),
    FlagControl('reveal', 'Show button', initial: true),
    FlagControl('error', 'Error'),
    FlagControl('enabled', 'Enabled', initial: true),
  ],
  variants: <Variant>[
    Variant('Password', <String, Object>{}),
    Variant('Empty', <String, Object>{'filled': false}),
    Variant('With an error', <String, Object>{'error': true}),
    Variant('No button', <String, Object>{'reveal': false}),
  ],
);

// Content unavailable

const Map<String, (String, IconData, String, String, String)> _empty =
    <String, (String, IconData, String, String, String)>{
      'search': (
        'No results',
        Icons.search_off_rounded,
        'search_off',
        'Check the spelling or try another word.',
        'Clear search',
      ),
      'offline': (
        'You are offline',
        Icons.wifi_off_rounded,
        'wifi_off',
        'Connect to the internet to see your feed.',
        'Try again',
      ),
      'inbox': (
        'No messages',
        Icons.inbox_rounded,
        'inbox',
        'New messages show up here.',
        'Write one',
      ),
    };

String _unavailableCode(Values v) {
  final (String title, _, String icon, String description, String action) =
      _empty[v.choice('what')]!;
  return dartCall('GlassContentUnavailable', <(String, String?)>[
    ('title', "'$title'"),
    ('icon', v.flag('icon') ? 'const Icon(Icons.$icon)' : null),
    ('description', v.flag('text') ? "'$description'" : null),
    (
      'actions',
      v.flag('action')
          ? "[GlassButton(onPressed: undo, child: const Text('$action'))]"
          : null,
    ),
  ]);
}

Widget _unavailable(BuildContext context, Values v, SetValue set) {
  final (String title, IconData icon, _, String description, String action) =
      _empty[v.choice('what')]!;
  return Center(
    child: SizedBox(
      width: 320,
      child: pane(
        context,
        padding: EdgeInsets.zero,
        radius: 28,
        GlassContentUnavailable(
          title: title,
          icon: v.flag('icon') ? Icon(icon) : null,
          description: v.flag('text') ? description : null,
          actions: <Widget>[
            if (v.flag('action'))
              GlassButton(onPressed: () {}, child: Text(action)),
          ],
        ),
      ),
    ),
  );
}

const ComponentSpec contentUnavailableSpec = ComponentSpec(
  size: Size(330, 280),
  wallpaper: 'orbits',
  build: _unavailable,
  code: _unavailableCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'what',
      'What is missing',
      initial: 'search',
      options: <String, String>{
        'search': 'Results',
        'offline': 'Network',
        'inbox': 'Messages',
      },
    ),
    FlagControl('icon', 'Icon', initial: true),
    FlagControl('text', 'Description', initial: true),
    FlagControl('action', 'Action', initial: true),
  ],
  variants: <Variant>[
    Variant('No results', <String, Object>{}),
    Variant('Offline', <String, Object>{'what': 'offline'}),
    Variant('Empty inbox', <String, Object>{'what': 'inbox', 'action': false}),
    Variant('Title only', <String, Object>{
      'icon': false,
      'text': false,
      'action': false,
    }),
  ],
);

// Swipe actions

const List<(String, IconData, Color?, String)> _rowActions =
    <(String, IconData, Color?, String)>[
      ('Delete', Icons.delete_outline_rounded, null, 'delete'),
      ('Flag', Icons.flag_rounded, Color(0xFF9A4D00), 'favourite'),
      ('Share', Icons.ios_share_rounded, Color(0xFF3634A3), 'share'),
    ];

const List<(String, String)> _letters = <(String, String)>[
  ('Harbour at dusk', 'Mira Vale'),
  ('Tickets for Friday', 'North Pier'),
];

String _swipeCode(Values v) {
  final String trailing = <String>[
    for (final (String label, _, _, String call) in _rowActions.take(
      v.number('count').round(),
    ))
      "GlassSwipeAction(label: '$label', "
          '${label == 'Delete' ? 'destructive: true, ' : ''}'
          'onPressed: $call)',
  ].join(',\n    ');
  return dartCall('GlassSwipeActions', <(String, String?)>[
    (
      'leading',
      v.flag('leading')
          ? "[GlassSwipeAction(label: 'Read', onPressed: done)]"
          : null,
    ),
    ('trailing', '[\n    $trailing,\n  ]'),
    ('allowsFullSwipe', unless(v.flag('full'), true, 'false')),
    ('actionWidth', unless(n(v.number('width')), '80', n(v.number('width')))),
    ('child', "const GlassListTile(title: 'Harbour at dusk')"),
  ]);
}

Widget _swipe(BuildContext context, Values v, SetValue set) {
  final int count = v.number('count').round();
  final double width = v.number('width');
  final bool leading = v.flag('leading');
  final String open = v.choice('open');
  // How far each row is pulled: to the end if positive.
  double by(int row) => switch (open) {
    'end' => row == 0 ? -count * width : 0,
    'start' => row == 0 && leading ? width : 0,
    'both' when row == 0 => leading ? width : 0,
    'both' => -count * width,
    _ => 0,
  };
  return Center(
    child: SizedBox(
      width: 340,
      child: GlassListSection(
        children: <Widget>[
          for (final (int i, (String title, String from)) in _letters.indexed)
            GlassSwipeActions(
              // Made again, and so closed or opened again, when these change.
              key: ValueKey<String>('$i $open $count $width $leading'),
              allowsFullSwipe: v.flag('full'),
              actionWidth: width,
              leading: <GlassSwipeAction>[
                if (leading)
                  GlassSwipeAction(
                    label: 'Read',
                    icon: const Icon(Icons.mark_email_read_rounded),
                    onPressed: () {},
                  ),
              ],
              trailing: <GlassSwipeAction>[
                for (final (String label, IconData icon, Color? colour, _)
                    in _rowActions.take(count))
                  GlassSwipeAction(
                    label: label,
                    icon: Icon(icon),
                    color: colour,
                    destructive: label == 'Delete',
                    onPressed: () {},
                  ),
              ],
              child: SwipeOpen(
                by: by(i),
                child: GlassListTile(title: title, subtitle: from),
              ),
            ),
        ],
      ),
    ),
  );
}

const ComponentSpec swipeActionsSpec = ComponentSpec(
  size: Size(350, 150),
  wallpaper: 'ribbon',
  build: _swipe,
  code: _swipeCode,
  controls: <Control<Object>>[
    ChoiceControl(
      'open',
      'Shown open',
      initial: 'both',
      options: <String, String>{
        'both': 'Both sides',
        'closed': 'Closed',
        'start': 'Leading',
        'end': 'Trailing',
      },
    ),
    CountControl('count', 'Trailing actions', initial: 2, min: 1, max: 3),
    FlagControl('leading', 'Leading action', initial: true),
    FlagControl('full', 'A full swipe runs', initial: true),
    NumberControl(
      'width',
      'Action width',
      initial: 76,
      min: 64,
      max: 96,
      unit: ' px',
    ),
  ],
  variants: <Variant>[
    Variant('Both sides', <String, Object>{}),
    Variant('Three actions', <String, Object>{
      'open': 'end',
      'count': 3.0,
      'width': 68.0,
    }),
    Variant('Leading', <String, Object>{'open': 'start'}),
    Variant('Closed', <String, Object>{'open': 'closed'}),
  ],
);
