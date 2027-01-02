// Pictures 9 and 19 to 26: scroll edges, looks, adapting, speed, tilt, neon, and the two of the
// comparison page.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit.dart';

final List<Picture> more = <Picture>[
  const Picture('09-scroll-edge', _scrollEdge),
  const Picture('19-looks', _looks),
  const Picture('20-for-everybody', _everybody),
  const Picture('21-one-copy', _copies),
  const Picture('22-tilt', _tilt),
  const Picture('23-neon', _neon),
  const Picture('24-blur-and-refraction', _refraction),
  const Picture('26-swiftui-names', _names),
  const Picture('27-neon-light', _neonLight),
];

Widget _words(
  String words, [
  double size = 15,
  FontWeight weight = FontWeight.w600,
]) => Text(words, style: text(size, weight: weight));

Future<void> _scrollEdge(Stage stage) async {
  Widget scene(bool soft) => Stack(
    children: <Widget>[
      Positioned.fill(
        child: GlassScrollEdge(
          top: soft ? 110 : 112,
          style: soft ? GlassScrollEdgeStyle.soft : GlassScrollEdgeStyle.hard,
          color: panel,
          child: const Walks(scroll: 66, top: 22, title: ''),
        ),
      ),
      if (soft)
        for (final (double x, IconData icon) in const <(double, IconData)>[
          (16, Icons.arrow_back_rounded),
          (300, Icons.more_horiz_rounded),
        ])
          Positioned(
            left: x,
            top: 16,
            width: 48,
            height: 48,
            child: GlassSurface(
              borderRadius: 24,
              child: Icon(icon, color: ink),
            ),
          )
      else ...<Widget>[
        Positioned(
          left: 20,
          top: 16,
          child: _words('Walks', 24, FontWeight.w700),
        ),
        Positioned(right: 20, top: 22, child: _words('Edit', 16)),
        Positioned(
          left: 16,
          right: 16,
          top: 62,
          height: 38,
          child: GlassSegmentedControl<int>(
            children: const <int, Widget>{
              0: Text('Near'),
              1: Text('Short'),
              2: Text('Saved'),
            },
            groupValue: 0,
            onValueChanged: (_) {},
          ),
        ),
      ],
    ],
  );
  await stage.show(
    470,
    Stack(
      children: <Widget>[
        for (final bool soft in <bool>[true, false]) ...<Widget>[
          Positioned(
            left: soft ? 24 : 412,
            top: 20,
            child: Screen(width: 364, height: 370, child: scene(soft)),
          ),
          ...note(
            soft ? 'Soft edge' : 'Hard edge',
            soft
                ? 'below a few floating buttons'
                : 'below a dense bar with text',
            soft ? 206 : 594,
            404,
            align: TextAlign.center,
          ),
        ],
      ],
    ),
  );
  await stage.shoot();
}

/// Big words and stripes, which show what a lens does.
class _Signs extends StatelessWidget {
  const _Signs({this.words = 'OLD ORCHARD  RIVER STEPS', this.size = 44});
  final String words;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: Paint2((Canvas canvas, Size s) {
      canvas.drawColor(const Color(0xFF1B2440), BlendMode.src);
      for (double x = -s.height; x < s.width; x += 44) {
        canvas.drawPath(
          Path()
            ..moveTo(x, s.height)
            ..lineTo(x + 16, s.height)
            ..lineTo(x + 16 + s.height, 0)
            ..lineTo(x + s.height, 0)
            ..close(),
          Paint()..color = hues[((x / 44).round() % hues.length).abs()],
        );
      }
    }),
    child: OverflowBox(
      maxWidth: double.infinity,
      maxHeight: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < 3; i++)
            Text(
              i.isOdd ? words.split('  ').reversed.join('  ') : words,
              softWrap: false,
              style: text(size, weight: FontWeight.w800, height: 1.35),
            ),
        ],
      ),
    ),
  );
}

Future<void> _looks(Stage stage) async {
  const List<(String, String, String, GlassOpticalSpec)> looks =
      <(String, String, String, GlassOpticalSpec)>[
        (
          'iosRegular',
          'Most bars, buttons and menus',
          'the usual choice',
          GlassOpticalSpec.iosRegular,
        ),
        (
          'iosClear',
          'A few large controls over pictures',
          'careful: small text',
          GlassOpticalSpec.iosClear,
        ),
        (
          'frosted',
          'Sheets, long text, forms',
          'careful: little shows through',
          GlassOpticalSpec.frosted,
        ),
        (
          'droplet',
          'Loupes, single round buttons',
          'careful: text',
          GlassOpticalSpec.droplet,
        ),
      ];
  await stage.show(
    640,
    Stack(
      children: <Widget>[
        for (final (
              int i,
              (String name, String good_, String care, GlassOpticalSpec spec),
            )
            in looks.indexed) ...<Widget>[
          Positioned(
            left: i.isEven ? 24 : 412,
            top: i < 2 ? 20 : 330,
            child: Screen(
              width: 364,
              height: 220,
              child: Stack(
                children: <Widget>[
                  const Positioned.fill(child: _Signs()),
                  Center(
                    child: SizedBox(
                      width: name == 'droplet' ? 150 : 250,
                      height: name == 'droplet' ? 150 : 130,
                      child: GlassSurface(
                        spec: spec,
                        borderRadius: name == 'droplet' ? 75 : 44,
                        child: const SizedBox(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          label(
            name,
            i.isEven ? 30 : 418,
            i < 2 ? 248 : 558,
            size: 19,
            weight: FontWeight.w700,
          ),
          label(good_, i.isEven ? 30 : 418, i < 2 ? 275 : 585, size: 15),
          label(
            care,
            i.isEven ? 30 : 418,
            i < 2 ? 296 : 606,
            size: 14,
            color: quiet,
          ),
        ],
      ],
    ),
  );
  await stage.shoot();
}

Future<void> _everybody(Stage stage) async {
  Widget screen({
    bool contrast = false,
    double scale = 1,
    TextDirection way = TextDirection.ltr,
  }) => Builder(
    builder: (BuildContext context) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(highContrast: contrast, textScaler: TextScaler.linear(scale)),
      child: Directionality(
        textDirection: way,
        child: Stack(
          children: <Widget>[
            const Positioned.fill(child: Landscape()),
            Positioned(
              left: 10,
              right: 10,
              top: 12,
              height: 48,
              child: GlassSurface(
                borderRadius: 24,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.arrow_back_rounded, size: 22, color: ink),
                    const SizedBox(width: 10),
                    _words('Walk', 16),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 12,
              child: GlassSurface(
                borderRadius: 24,
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _words('Mill pond', 18, FontWeight.w700),
                    const SizedBox(height: 4),
                    Text(
                      '3.7 km, quiet',
                      textDirection: TextDirection.ltr,
                      style: text(13),
                    ),
                    const SizedBox(height: 12),
                    GlassPlate(
                      radius: 18,
                      child: SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: Center(child: _words('Start', 15)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  final List<(String, String, Widget)> all = <(String, String, Widget)>[
    ('As usual', 'glass', screen()),
    ('High contrast', 'solid, with a border', screen(contrast: true)),
    ('Large text', 'text grows, glass with it', screen(scale: 1.5)),
    ('Right to left', 'the layout mirrors', screen(way: TextDirection.rtl)),
  ];
  await stage.show(
    430,
    Stack(
      children: <Widget>[
        for (final (int i, (String name, String what, Widget scene))
            in all.indexed) ...<Widget>[
          Positioned(
            left: 20.0 + i * 192,
            top: 20,
            child: Screen(width: 184, height: 340, radius: 24, child: scene),
          ),
          ...note(name, what, 112.0 + i * 192, 372, align: TextAlign.center),
        ],
      ],
    ),
  );
  await stage.shoot();
}

Future<void> _copies(Stage stage) async {
  const List<IconData> icons = <IconData>[
    Icons.skip_previous_rounded,
    Icons.play_arrow_rounded,
    Icons.skip_next_rounded,
    Icons.favorite_rounded,
  ];
  Widget four(double top, {required bool grouped}) {
    final Widget row = Stack(
      children: <Widget>[
        for (final (int i, IconData icon) in icons.indexed)
          Positioned(
            left: 214.0 + i * 104,
            top: 20,
            width: 60,
            height: 60,
            child: GlassSurface(
              borderRadius: 30,
              child: Icon(icon, size: 28, color: ink),
            ),
          ),
      ],
    );
    return Positioned(
      left: 0,
      right: 0,
      top: top,
      height: 100,
      child: grouped ? GlassLayerGroup(child: row) : row,
    );
  }

  await stage.show(
    380,
    Stack(
      children: <Widget>[
        const Positioned(
          left: 24,
          top: 20,
          width: 752,
          height: 340,
          child: Screen(child: Landscape()),
        ),
        four(86, grouped: false),
        four(248, grouped: true),
        Positioned.fill(
          child: CustomPaint(
            painter: Paint2((Canvas canvas, Size _) {
              void copy(Rect r) => dashed(
                canvas,
                Path()..addRRect(
                  RRect.fromRectAndRadius(r, const Radius.circular(10)),
                ),
                ink,
                stroke: 1.8,
              );
              for (int i = 0; i < 4; i++) {
                copy(Rect.fromLTWH(202.0 + i * 104, 94, 84, 84));
              }
              copy(const Rect.fromLTWH(202, 256, 396, 84));
            }),
          ),
        ),
        _tag('Each on its own: 4 copies of the screen', 44),
        _tag('One GlassLayerGroup: they share 1 copy', 206),
      ],
    ),
  );
  await stage.shoot();
}

Widget _tag(String words, double top, {double left = 0, double right = 0}) =>
    Positioned(
      left: left,
      right: right,
      top: top,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xEB0F131B),
            borderRadius: BorderRadius.circular(16),
          ),
          child: _words(words, 17),
        ),
      ),
    );

Future<void> _tilt(Stage stage) async {
  Widget card(String key) => GlassCard(
    key: ValueKey<String>(key),
    tilt: GlassTilt.card,
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GlassDepth(z: 36, child: _words('Aurora', 32, FontWeight.w700)),
        GlassDepth(
          z: 18,
          child: _words('Floats above the face', 15, FontWeight.w500),
        ),
        const Spacer(),
        const GlassDepth(
          z: 28,
          child: Icon(Icons.contactless_rounded, size: 34, color: ink),
        ),
      ],
    ),
  );
  await stage.show(
    460,
    Stack(
      children: <Widget>[
        const Positioned.fill(child: Landscape()),
        Positioned(
          left: 50,
          top: 130,
          width: 300,
          height: 200,
          child: card('flat'),
        ),
        Positioned(
          left: 450,
          top: 130,
          width: 300,
          height: 200,
          child: card('turned'),
        ),
        _tag('At rest: flat', 40, right: 400),
        _tag('Pointer at a corner: it turns', 40, left: 400),
        _tag(
          'GlassTilt.card turns the glass; GlassDepth lifts the layers',
          390,
        ),
      ],
    ),
  );
  final TestGesture mouse = await stage.tester.createGesture(
    kind: PointerDeviceKind.mouse,
  );
  await mouse.addPointer(location: const Offset(400, 440));
  const Offset at = Offset(728, 150);
  await mouse.moveTo(const Offset(700, 170));
  await mouse.moveTo(at);
  stage.finger(at);
  await stage.wait(1800);
  await stage.shoot();
  await mouse.removePointer();
}

Future<void> _neon(Stage stage) async {
  const Color cyan = Color(0xFF00E5FF), pink = Color(0xFFFF2D95);
  Widget wall(Widget child) => GlassGlowScope(
    child: ColoredBox(
      color: const Color(0xFF0A0B12),
      child: CustomPaint(
        painter: Paint2((Canvas canvas, Size s) {
          final Paint brick = Paint()..color = const Color(0xFF151824);
          for (int row = 0; row * 24 < s.height; row++) {
            for (double x = row.isOdd ? -30 : 0; x < s.width; x += 62) {
              canvas.drawRect(Rect.fromLTWH(x, row * 24.0, 58, 20), brick);
            }
          }
        }),
        child: child,
      ),
    ),
  );
  const String about =
      'Fresh bread until nine. Ask at the counter for the seeded loaf.';
  Widget scene(bool right) => wall(
    Stack(
      children: <Widget>[
        Positioned(
          left: 0,
          right: 0,
          top: 34,
          child: Center(
            child: NeonText(
              'Open late',
              color: pink,
              style: text(54, weight: FontWeight.w300),
            ),
          ),
        ),
        Positioned(
          left: 30,
          right: 30,
          top: 140,
          height: 150,
          child: GlassSurface(
            borderRadius: 30,
            padding: const EdgeInsets.all(22),
            child: right
                ? Text(
                    about,
                    style: text(18, weight: FontWeight.w500, height: 1.5),
                  )
                : NeonText(
                    about,
                    color: cyan,
                    style: text(18, weight: FontWeight.w300, height: 1.5),
                  ),
          ),
        ),
        if (!right) ...<Widget>[
          const Positioned(
            left: 16,
            top: 20,
            child: NeonIcon(Icons.favorite, size: 44),
          ),
          const Positioned(
            right: 16,
            top: 98,
            child: NeonIcon(Icons.star, size: 44, color: cyan),
          ),
          Positioned(
            left: 40,
            top: 306,
            child: NeonText(
              'SALE!',
              color: cyan,
              style: text(34, weight: FontWeight.w300),
            ),
          ),
          Positioned(
            right: 40,
            top: 306,
            child: NeonText(
              'NEW',
              color: pink,
              style: text(34, weight: FontWeight.w300),
            ),
          ),
        ],
      ],
    ),
  );
  await pair(
    stage,
    doScene: scene(true),
    dontScene: scene(false),
    doWords: 'One tube as a sign; text stays plain',
    dontWords: 'Tubes everywhere and glowing body text',
  );
  await stage.wait(1500);
  await stage.shoot();
}

Future<void> _refraction(Stage stage) async {
  const Rect at = Rect.fromLTWH(47, 70, 270, 150);
  Widget scene(bool glass) => Stack(
    children: <Widget>[
      const Positioned.fill(child: _Signs(words: 'HARBOUR WALK', size: 40)),
      Positioned.fromRect(
        rect: at,
        child: glass
            ? GlassSurface(
                spec: GlassOpticalSpec.iosClear.copyWith(
                  edgeWidth: 60,
                  edgeBend: 130,
                  clearWidth: 60,
                ),
                borderRadius: 60,
                child: const SizedBox(),
              )
            : ClipPath(
                clipper: const ShapeBorderClipper(
                  shape: SuperellipseBorder(radius: 60),
                ),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                  child: const ColoredBox(color: Color(0x1AFFFFFF)),
                ),
              ),
      ),
    ],
  );
  await stage.show(
    380,
    Stack(
      children: <Widget>[
        for (final bool glass in <bool>[false, true]) ...<Widget>[
          Positioned(
            left: glass ? 412 : 24,
            top: 20,
            child: Screen(width: 364, height: 280, child: scene(glass)),
          ),
          ...note(
            glass ? 'Liquid Glass' : 'A plain blur',
            glass
                ? 'the edge bends what lies behind'
                : 'everything stays where it was',
            glass ? 594 : 206,
            314,
            align: TextAlign.center,
          ),
        ],
      ],
    ),
  );
  await stage.shoot();
}

Future<void> _names(Stage stage) async {
  final Map<String, GlobalKey> keys = <String, GlobalKey>{
    for (final String k in <String>[
      'nav',
      'menu',
      'search',
      'effect',
      'toggle',
      'button',
      'extra',
      'tabs',
    ])
      k: GlobalKey(),
  };
  Widget phone() => SizedBox(
    width: 320,
    height: 580,
    child: Stack(
      children: <Widget>[
        const Positioned.fill(child: Landscape()),
        Positioned(
          left: 12,
          right: 12,
          top: 14,
          child: GlassNavigationBar(
            key: keys['nav'],
            title: const Text('Walks'),
            trailing: GlassMenuButton(
              key: keys['menu'],
              semanticsLabel: 'More',
              showsBackground: false,
              items: <GlassMenuItem>[
                GlassMenuItem(label: 'Sort', onSelected: () {}),
              ],
              child: const Icon(Icons.more_horiz_rounded),
            ),
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          top: 84,
          child: GlassSearchBar(key: keys['search']),
        ),
        Positioned(
          left: 12,
          top: 170,
          child: KeyedSubtree(
            key: keys['effect'],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              child: _words('Mill pond', 18),
            ).glassEffect(),
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          top: 262,
          height: 60,
          child: GlassSurface(
            borderRadius: 30,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: <Widget>[
                Expanded(child: _words('Keep offline', 16)),
                GlassSwitch(
                  key: keys['toggle'],
                  value: true,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 60,
          right: 60,
          top: 352,
          child: GlassButton(
            key: keys['button'],
            variant: GlassButtonVariant.prominent,
            controlSize: GlassControlSize.large,
            onPressed: () {},
            child: const Text('Start walking'),
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: 14,
          child: GlassTabBar(
            key: keys['tabs'],
            currentIndex: 0,
            onTap: (_) {},
            accessory: Center(
              key: keys['extra'],
              child: _words('Now: Pine ridge', 14),
            ),
            items: const <GlassTabItem>[
              GlassTabItem(label: 'Walks', icon: Icon(Icons.map_rounded)),
              GlassTabItem(label: 'Saved', icon: Icon(Icons.bookmark_rounded)),
              GlassTabItem(label: 'Me', icon: Icon(Icons.person_rounded)),
            ],
          ),
        ),
      ],
    ),
  );

  Widget page(List<Widget> over) => Stack(
    children: <Widget>[
      Positioned(
        left: 240,
        top: 20,
        child: Screen(width: 320, height: 580, radius: 36, child: phone()),
      ),
      ...over,
    ],
  );
  await stage.show(620, page(const <Widget>[]));
  Rect of(String k) => stage.tester.getRect(find.byKey(keys[k]!));

  // The key, which side, SwiftUI's name, ours.
  const List<(String, bool, String, String)> calls =
      <(String, bool, String, String)>[
        ('nav', true, 'NavigationStack’s bar', 'GlassNavigationBar'),
        ('search', true, '.searchable', 'GlassSearchBar'),
        ('effect', true, '.glassEffect(_:in:)', '.glassEffect()'),
        ('extra', true, 'tabViewBottomAccessory', 'GlassTabBar.accessory'),
        ('menu', false, 'Menu', 'GlassMenuButton'),
        ('toggle', false, 'Toggle', 'GlassSwitch'),
        (
          'button',
          false,
          '.buttonStyle(.glassProminent)',
          'GlassButton, prominent',
        ),
        ('tabs', false, 'TabView', 'GlassTabBar'),
      ];
  final List<Widget> over = <Widget>[];
  for (final (String k, bool left, String theirs, String ours) in calls) {
    final Rect r = of(k);
    final double y = switch (k) {
      'tabs' => r.bottom - 30,
      _ => r.center.dy,
    };
    final Offset end = switch (k) {
      'nav' => Offset(r.left + 22, y),
      'search' => Offset(r.left + 14, y),
      'effect' => Offset(r.left + 8, y),
      'extra' => Offset(r.left - 6, y),
      'menu' => Offset(r.right - 2, y),
      'toggle' => Offset(r.right + 2, y),
      'button' => Offset(r.right - 10, y),
      _ => Offset(548, y),
    };
    over
      ..add(
        Leaders(<List<Offset>>[
          <Offset>[Offset(left ? 226 : 574, y), end],
        ]),
      )
      ..addAll(<Widget>[
        label(
          theirs,
          left ? 220 : 580,
          y - 21,
          size: 14,
          color: quiet,
          align: left ? TextAlign.right : TextAlign.left,
        ),
        label(
          ours,
          left ? 220 : 580,
          y + 1,
          size: 16,
          weight: FontWeight.w700,
          align: left ? TextAlign.right : TextAlign.left,
        ),
      ]);
  }
  over
    ..add(label('SwiftUI name', 16, 560, size: 14, color: quiet))
    ..add(label('Our name', 16, 580, size: 16, weight: FontWeight.w700));
  await stage.show(620, page(over));
  await stage.shoot();
}

Future<void> _neonLight(Stage stage) async {
  await stage.show(
    360,
    const GlassGlowScope(
      child: ColoredBox(
        color: Color(0xFF0A0B12),
        child: Stack(
          children: <Widget>[
            Positioned(
              left: 86,
              top: 130,
              child: NeonText(
                'Open late',
                style: TextStyle(fontSize: 54, fontFamily: font),
              ),
            ),
            Positioned(
              left: 380,
              top: 106,
              width: 220,
              height: 128,
              child: GlassSurface(borderRadius: 40, child: SizedBox()),
            ),
            Positioned(
              left: 622,
              top: 134,
              width: 72,
              height: 72,
              child: GlassSurface(borderRadius: 36, child: SizedBox()),
            ),
            Positioned(
              left: 712,
              top: 146,
              child: NeonIcon(
                Icons.music_note,
                size: 48,
                color: Color(0xFF00E5FF),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await stage.wait(1500);
  stage.finger(null);
  await stage.shoot();
}
