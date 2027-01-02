// Pictures 11 to 18: the same scene twice, right and wrong.
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit.dart';

final List<Picture> pairs = <Picture>[
  const Picture('11-where', _where),
  const Picture('12-stacking', _stacking),
  const Picture('13-amount', _amount),
  const Picture('14-behind-it', _behind),
  const Picture('15-text', _text),
  const Picture('16-colour', _colour),
  const Picture('17-size', _size),
  const Picture('18-appearing', _appearing),
];

Future<void> _show(
  Stage stage,
  Widget doScene,
  Widget dontScene,
  String doWords,
  String dontWords,
) async {
  await pair(
    stage,
    doScene: doScene,
    dontScene: dontScene,
    doWords: doWords,
    dontWords: dontWords,
  );
  await stage.shoot();
}

Widget _at(
  double left,
  double top,
  double width,
  double height,
  Widget child,
) => Positioned(
  left: left,
  top: top,
  width: width,
  height: height,
  child: child,
);

/// A piece of glass with something in its middle.
Widget _glass(
  Widget? child, {
  double radius = 100,
  Color? tint,
  GlassOpticalSpec? spec,
  double presence = 1,
}) => GlassSurface(
  borderRadius: radius,
  tint: tint,
  spec: spec,
  presence: presence,
  child: Center(child: child),
);

Widget _words(String words, [double size = 15]) =>
    Text(words, style: text(size, weight: FontWeight.w600));

Widget _tabs() => _glass(
  Row(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    children: <Widget>[
      for (final (IconData i, String n) in const <(IconData, String)>[
        (Icons.map_rounded, 'Walks'),
        (Icons.bookmark_rounded, 'Saved'),
        (Icons.person_rounded, 'Me'),
      ])
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(i, size: 22, color: ink),
            Text(n, style: text(13, weight: FontWeight.w600)),
          ],
        ),
    ],
  ),
);

Future<void> _where(Stage stage) async {
  Widget scene(bool right) => Stack(
    children: <Widget>[
      const Positioned.fill(child: ColoredBox(color: panel)),
      const Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: 96,
        child: Landscape(),
      ),
      for (int i = 0; i < 3; i++)
        _at(
          12,
          108 + i * 76,
          340,
          68,
          right
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Walk(i),
                )
              : GlassSurface(
                  borderRadius: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Walk(i),
                ),
        ),
      _at(20, 286, 250, 60, _tabs()),
      _at(284, 286, 60, 60, _glass(const Icon(Icons.search_rounded, size: 26))),
    ],
  );
  await _show(
    stage,
    scene(true),
    scene(false),
    'Glass for the controls; rows stay plain',
    'A glass card for every row of the list',
  );
}

Future<void> _stacking(Stage stage) async {
  Widget scene(bool right) {
    Widget row(IconData icon, String words) {
      final Widget child = Row(
        children: <Widget>[
          const SizedBox(width: 16),
          Icon(icon, size: 22, color: ink),
          const SizedBox(width: 12),
          _words(words, 16),
        ],
      );
      return SizedBox(
        height: 52,
        // GlassPlate is plain when it lies on glass; a GlassSurface is not.
        child: right
            ? GlassPlate(radius: 18, child: child)
            : GlassSurface(borderRadius: 18, child: child),
      );
    }

    return Stack(
      children: <Widget>[
        const Positioned.fill(child: Landscape(day: true)),
        _at(
          24,
          40,
          316,
          284,
          GlassSurface(
            borderRadius: 36,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _words('Harbour walk', 22),
                const SizedBox(height: 14),
                row(Icons.bookmark_rounded, 'Save for later'),
                const SizedBox(height: 10),
                row(Icons.ios_share_rounded, 'Send to a friend'),
                const SizedBox(height: 10),
                row(Icons.download_rounded, 'Keep offline'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  await _show(
    stage,
    scene(true),
    scene(false),
    'One layer of glass, plain shapes on it',
    'Glass on glass: rims and shadows pile up',
  );
}

Future<void> _amount(Stage stage) async {
  Widget round(IconData icon) => _glass(Icon(icon, size: 22, color: ink));
  Widget scene(bool right) => Stack(
    children: <Widget>[
      const Positioned.fill(child: Landscape()),
      _at(16, 16, 48, 48, round(Icons.arrow_back_rounded)),
      _at(300, 16, 48, 48, round(Icons.more_horiz_rounded)),
      _at(
        40,
        286,
        284,
        58,
        _glass(
          Row(
            children: <Widget>[
              const SizedBox(width: 9),
              const Tile(3, size: 40, radius: 20),
              const SizedBox(width: 12),
              Expanded(child: _words('Pine ridge')),
              const Icon(Icons.play_arrow_rounded, size: 28, color: ink),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
      if (!right) ...<Widget>[
        _at(76, 16, 212, 48, _glass(_words('Pine ridge', 17))),
        for (final (int i, String n) in const <String>[
          'Easy',
          'Shade',
          'Water',
        ].indexed)
          _at(16 + i * 113, 76, 104, 36, _glass(_words(n, 14))),
        _at(16, 124, 160, 72, _glass(_words('6.1 km', 20), radius: 20)),
        _at(188, 124, 160, 72, _glass(_words('2 h 10', 20), radius: 20)),
        _at(
          16,
          208,
          332,
          66,
          _glass(_words('Start at the old gate'), radius: 20),
        ),
      ],
    ],
  );
  await _show(
    stage,
    scene(true),
    scene(false),
    'A few pieces: the picture stays the subject',
    'A screen full of glass: nothing leads',
  );
}

Future<void> _behind(Stage stage) async {
  Widget scene(Widget behind) => Stack(
    children: <Widget>[
      Positioned.fill(child: behind),
      _at(
        22,
        100,
        320,
        150,
        GlassSurface(
          borderRadius: 40,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _words('Harbour walk', 22),
                Text('2.4 km, mostly flat', style: text(15)),
              ],
            ),
          ),
        ),
      ),
      _at(20, 286, 250, 60, _tabs()),
      _at(284, 286, 60, 60, _glass(const Icon(Icons.search_rounded, size: 26))),
    ],
  );
  await _show(
    stage,
    scene(const Landscape()),
    scene(const ColoredBox(color: Color(0xFF55585E))),
    'Colour and detail for the glass to bend',
    'A plain grey page: nothing to bend',
  );
}

Future<void> _text(Stage stage) async {
  Widget scene(bool right) => Stack(
    children: <Widget>[
      const Positioned.fill(child: Landscape(day: true)),
      _at(
        20,
        52,
        324,
        256,
        GlassSurface(
          borderRadius: 32,
          spec: right
              ? GlassOpticalSpec.iosRegular.copyWith(tint: -0.58)
              : GlassOpticalSpec.iosClear,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Before you go',
                style: text(
                  22,
                  weight: right ? FontWeight.w700 : FontWeight.w200,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'The path floods after heavy rain. Take the upper steps past the '
                'mill, and allow ten minutes more. The gate closes at dusk.',
                style: text(
                  16,
                  weight: right ? FontWeight.w500 : FontWeight.w200,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
  await _show(
    stage,
    scene(true),
    scene(false),
    'Regular glass, dimmed, below text: 4.5:1 or better',
    'Thin text on clear glass over a bright picture',
  );
}

Future<void> _colour(Stage stage) async {
  const List<(IconData, String)> actions = <(IconData, String)>[
    (Icons.ios_share_rounded, 'Share'),
    (Icons.bookmark_rounded, 'Save'),
    (Icons.map_rounded, 'Map'),
  ];
  Widget scene(bool right) => Stack(
    children: <Widget>[
      const Positioned.fill(child: Landscape()),
      for (final (int i, (IconData icon, String name)) in actions.indexed)
        _at(
          24 + i * 108,
          206,
          100,
          52,
          _glass(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 20, color: ink),
                const SizedBox(width: 6),
                _words(name),
              ],
            ),
            tint: right
                ? null
                : const <Color>[
                    Color(0xE6B4236B),
                    Color(0xE6137A4A),
                    Color(0xE69A5200),
                  ][i],
          ),
        ),
      _at(
        24,
        274,
        316,
        56,
        _glass(
          _words('Start walking', 17),
          tint: right ? const Color(0xF00A63CC) : const Color(0xE66B32C9),
        ),
      ),
    ],
  );
  await _show(
    stage,
    scene(true),
    scene(false),
    'Colour on the one main action',
    'A tint for every button: which one matters?',
  );
}

Future<void> _size(Stage stage) async {
  const List<IconData> icons = <IconData>[
    Icons.skip_previous_rounded,
    Icons.play_arrow_rounded,
    Icons.skip_next_rounded,
    Icons.favorite_rounded,
  ];
  Widget scene(bool right) {
    final double size = right ? 44 : 26;
    final double gap = right ? 14 : 3;
    final double left = (364 - 4 * size - 3 * gap) / 2;
    return Stack(
      children: <Widget>[
        const Positioned.fill(child: Landscape()),
        for (final (int i, IconData icon) in icons.indexed)
          _at(
            left + i * (size + gap),
            180 - size / 2,
            size,
            size,
            _glass(Icon(icon, size: right ? 24 : 16, color: ink)),
          ),
        Positioned.fill(
          child: CustomPaint(
            painter: Paint2((Canvas canvas, Size _) {
              if (right) {
                for (int i = 0; i < 4; i++) {
                  dashed(
                    canvas,
                    Path()..addRect(
                      Rect.fromLTWH(left + i * (size + gap), 158, 44, 44),
                    ),
                    ink,
                  );
                }
              } else {
                // A fingertip is about 44 wide: here it lies on two buttons.
                final Offset c = Offset(left + size * 2 + gap * 1.5, 180);
                canvas.drawCircle(
                  c,
                  22,
                  Paint()..color = const Color(0x70FFFFFF),
                );
                dashed(
                  canvas,
                  Path()..addOval(Rect.fromCircle(center: c, radius: 22)),
                  ink,
                );
              }
            }),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 228,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xE60F131B),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _words(
                right
                    ? 'each 44 × 44 to touch'
                    : '26 × 26: one finger, two buttons',
              ),
            ),
          ),
        ),
      ],
    );
  }

  await _show(
    stage,
    scene(true),
    scene(false),
    'Room to hit, also for small icons',
    'Small targets close together',
  );
}

Future<void> _appearing(Stage stage) async {
  Widget scene(bool right) => Stack(
    children: <Widget>[
      const Positioned.fill(child: Landscape()),
      for (final (int i, double at) in const <double>[
        0.35,
        0.7,
        1,
      ].indexed) ...<Widget>[
        _at(
          28,
          28 + i * 110,
          190,
          84,
          right
              ? _glass(
                  Opacity(opacity: at, child: _words('Saved', 20)),
                  radius: 30,
                  presence: at,
                )
              : Opacity(
                  opacity: at,
                  child: _glass(_words('Saved', 20), radius: 30),
                ),
        ),
        Positioned(
          left: 232,
          top: 56 + i * 110,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xE60F131B),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${right ? 'presence' : 'opacity'} $at',
              style: text(14, weight: FontWeight.w600),
            ),
          ),
        ),
      ],
    ],
  );
  await _show(
    stage,
    scene(true),
    scene(false),
    'With presence the lens forms as it comes',
    'In an Opacity the glass cannot see behind it',
  );
}
