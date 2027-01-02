// Pictures 1 to 4: what glass and a screen are made of.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit.dart';

final List<Picture> structure = <Picture>[
  const Picture('01-anatomy', _anatomy),
  const Picture('02-screen-layers', _layers),
  const Picture('03-concentric-corners', _concentric),
  const Picture('04-groups', _groups),
];

// ------------------------------------------------------------------ exploded views

/// A glass that does nothing but what is named.
const GlassOpticalSpec _nothing = GlassOpticalSpec(
  blurSigma: 0,
  rimBlurSigma: 0,
  edgeBend: 0,
  reflect: 0,
  prism: 0,
  rimStrength: 0,
  gloss: 0,
  innerDark: 0,
  tint: 0,
  shadowOpacity: 0,
  grainOpacity: 0,
);

const Rect _pill = Rect.fromLTWH(50, 48, 260, 120);
const double _round = 44;
const Size _plane = Size(360, 220);

Widget _glass(GlassOpticalSpec spec, {Widget? behind, Widget? child}) => Stack(
  children: <Widget>[
    Positioned.fromRect(
      rect: Offset.zero & _plane,
      child: behind ?? const SizedBox(),
    ),
    Positioned.fromRect(
      rect: _pill,
      child: GlassSurface(
        spec: spec,
        borderRadius: _round,
        child: child ?? const SizedBox.expand(),
      ),
    ),
  ],
);

Path _outline(Rect at, double radius) =>
    SuperellipseBorder(radius: radius).getOuterPath(at);

// One plane of an exploded view: a picture in logical pixels, laid flat in space.
class _Sheet {
  const _Sheet(
    this.image, {
    this.clip,
    this.blend = BlendMode.srcOver,
    this.fill,
  });
  final ui.Image image;
  final Path? clip;
  final BlendMode blend;
  final Color? fill;
}

class _Exploded extends CustomPainter {
  const _Exploded(
    this.sheets,
    this.size,
    this.u,
    this.v,
    this.origins,
    this.radius,
  );
  final List<_Sheet> sheets;
  final Size size;
  final Offset u, v;
  final List<Offset> origins;
  final double radius;

  Offset at(int i, double x, double y) => origins[i] + u * x + v * y;

  @override
  void paint(Canvas canvas, Size _) {
    final Path frame = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    // The corners of one sheet lie right above those of the next.
    for (final Offset c in <Offset>[
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
    ]) {
      final Offset a = at(0, c.dx, c.dy), b = at(sheets.length - 1, c.dx, c.dy);
      dashed(
        canvas,
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy),
        faint,
      );
    }
    for (int i = 0; i < sheets.length; i++) {
      final _Sheet s = sheets[i];
      canvas
        ..save()
        ..transform(Float64ListOf.affine(u, v, origins[i]));
      canvas.save();
      canvas.clipPath(frame);
      if (s.fill != null) canvas.drawPath(frame, Paint()..color = s.fill!);
      if (s.clip != null) canvas.clipPath(s.clip!);
      canvas.drawImageRect(
        s.image,
        Offset.zero & (size * 2),
        Offset.zero & size,
        Paint()
          ..blendMode = s.blend
          ..filterQuality = FilterQuality.high,
      );
      canvas.restore();
      canvas.drawPath(
        frame,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0xFF7A879E),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Exploded old) => true;
}

abstract final class Float64ListOf {
  static Float64List affine(Offset u, Offset v, Offset o) =>
      Float64List.fromList(<double>[
        u.dx, u.dy, 0, 0, //
        v.dx, v.dy, 0, 0,
        0, 0, 1, 0,
        o.dx, o.dy, 0, 1,
      ]);
}

Future<void> _anatomy(Stage stage) async {
  Future<ui.Image> layer(Widget child) async {
    await stage.show(
      _plane.height,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox.fromSize(size: _plane, child: child),
      ),
    );
    return stage.image();
  }

  const Widget land = Landscape();
  const Color black = Color(0xFF000000);
  final ui.Image content = await layer(land);
  final ui.Image shadow = await layer(
    _glass(
      _nothing.copyWith(
        shadowOpacity: 0.75,
        shadowSize: 150,
        shadowOffsetY: 60,
      ),
      behind: const ColoredBox(color: Color(0xFFC3CCDA)),
    ),
  );
  final ui.Image lens = await layer(
    _glass(
      _nothing.copyWith(
        blurSigma: 9,
        rimBlurSigma: 1,
        clearWidth: 90,
        edgeWidth: 150,
        edgeBend: 190,
        prism: 0.35,
      ),
      behind: land,
    ),
  );
  final ui.Image rim = await layer(
    _glass(
      _nothing.copyWith(rimStrength: 1.6, rimWidth: 3, gloss: 0.6),
      behind: const ColoredBox(color: black),
    ),
  );
  final ui.Image words = await layer(
    ColoredBox(
      color: black,
      child: Stack(
        children: <Widget>[
          Positioned.fromRect(
            rect: _pill,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(Icons.navigation_rounded, size: 42, color: ink),
                const SizedBox(width: 12),
                Text('Start', style: text(40, weight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  const Offset u = Offset(0.86, 0.24), v = Offset(-0.5, 0.4);
  final List<Offset> origins = <Offset>[
    for (int i = 0; i < 5; i++) Offset(138, 462.0 - i * 111),
  ];
  final Path pill = _outline(_pill, _round);
  const List<(String, String)> names = <(String, String)>[
    ('1  Content', 'Behind the glass: what it bends'),
    ('2  Shadow', 'Lifts it; starts at the outline'),
    ('3  Lens', 'Soft in the middle, bends at the edge'),
    ('4  Rim', 'Catches the light'),
    ('5  Label', 'On top, always sharp'),
  ];
  await stage.show(
    660,
    Stack(
      children: <Widget>[
        Positioned.fill(
          child: CustomPaint(
            painter: _Exploded(
              <_Sheet>[
                _Sheet(content),
                _Sheet(shadow),
                _Sheet(lens, clip: pill),
                _Sheet(rim, blend: BlendMode.plus),
                _Sheet(words, blend: BlendMode.plus),
              ],
              _plane,
              u,
              v,
              origins,
              20,
            ),
          ),
        ),
        for (int i = 0; i < 5; i++) ...<Widget>[
          ...note(names[i].$1, names[i].$2, 512, origins[i].dy + 62),
          Leaders(<List<Offset>>[
            <Offset>[
              Offset(500, origins[i].dy + 85),
              origins[i] + u * 348 + v * 105,
            ],
          ]),
        ],
      ],
    ),
  );
  await stage.shoot();
}

// ------------------------------------------------------------------ a screen

const Size _phone = Size(300, 460);

Future<void> _layers(Stage stage) async {
  const Rect bar = Rect.fromLTWH(14, 16, 272, 56);
  const Rect tabs = Rect.fromLTWH(14, 380, 272, 62);
  const Rect add = Rect.fromLTWH(222, 308, 60, 60);

  Future<ui.Image> shot(bool glass) async {
    await stage.show(
      _phone.height,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox.fromSize(
          size: _phone,
          child: Stack(
            children: <Widget>[
              const Positioned.fill(child: Walks(top: 84, title: '')),
              if (glass) ...<Widget>[
                Positioned.fromRect(
                  rect: bar,
                  child: GlassSurface(
                    borderRadius: 28,
                    child: Center(
                      child: Text(
                        'Walks',
                        style: text(20, weight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: add,
                  child: const GlassSurface(
                    borderRadius: 30,
                    tint: Color(0xE60A6CDB),
                    child: Icon(Icons.add_rounded, size: 32),
                  ),
                ),
                Positioned.fromRect(
                  rect: tabs,
                  child: GlassSurface(
                    borderRadius: 31,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: <Widget>[
                        for (final (IconData i, String n)
                            in const <(IconData, String)>[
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
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return stage.image();
  }

  final ui.Image flat = await shot(false);
  final ui.Image both = await shot(true);
  final Path controls = Path()
    ..addPath(_outline(bar, 28), Offset.zero)
    ..addPath(_outline(add, 30), Offset.zero)
    ..addPath(_outline(tabs, 31), Offset.zero);

  const Offset u = Offset(0.93, 0.13), v = Offset(-0.52, 0.44);
  const List<Offset> origins = <Offset>[Offset(250, 262), Offset(250, 40)];
  await stage.show(
    520,
    Stack(
      children: <Widget>[
        Positioned.fill(
          child: CustomPaint(
            painter: _Exploded(
              <_Sheet>[
                _Sheet(flat),
                _Sheet(both, clip: controls, fill: const Color(0x0FFFFFFF)),
              ],
              _phone,
              u,
              v,
              origins,
              28,
            ),
          ),
        ),
        ...note(
          'Floating layer: glass',
          'Bars and buttons, above the content',
          512,
          96,
        ),
        ...note('Content layer: flat', 'Lists, pictures and text', 512, 318),
        Leaders(<List<Offset>>[
          <Offset>[const Offset(500, 119), origins[1] + u * 270 + v * 44],
          <Offset>[const Offset(500, 341), origins[0] + u * 292 + v * 170],
        ]),
      ],
    ),
  );
  await stage.shoot();
}

// ------------------------------------------------------------------ concentric corners

Future<void> _concentric(Stage stage) async {
  const double outer = 132, gap = 40;
  const Offset corner = Offset(36, 36);

  Widget scene(bool right) {
    final double inner = right ? outer - gap : outer;
    final Offset c1 = corner + const Offset(outer, outer);
    final Offset c2 = corner + Offset(gap + inner, gap + inner);
    final Widget box = right
        ? const GlassConcentricRectangle(inset: gap, color: Color(0xE61C2B4A))
        : const Padding(
            padding: EdgeInsets.all(gap),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: Color(0xE61C2B4A),
                shape: SuperellipseBorder(radius: outer),
              ),
            ),
          );
    return Stack(
      children: <Widget>[
        const Positioned.fill(child: Landscape()),
        Positioned(
          left: corner.dx,
          top: corner.dy,
          width: 440,
          height: 440,
          child: GlassSurface(borderRadius: outer, child: box),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: Paint2((Canvas canvas, Size size) {
              void circle(Offset c, double r, Color colour) {
                dashed(
                  canvas,
                  Path()..addOval(Rect.fromCircle(center: c, radius: r)),
                  colour,
                  stroke: 1.6,
                );
                canvas.drawCircle(c, 4.5, Paint()..color = colour);
              }

              circle(c1, outer, ink);
              circle(c2, inner, right ? accent : const Color(0xFFFFC247));
              final Paint line = Paint()
                ..strokeWidth = 1.6
                ..color = ink;
              // Outer radius to the left, inner radius downwards.
              canvas
                ..drawLine(c1, c1 - const Offset(outer, 0), line)
                ..drawLine(
                  c2,
                  c2 + Offset(0, inner),
                  Paint()
                    ..strokeWidth = 1.6
                    ..color = right ? accent : const Color(0xFFFFC247),
                );
              // The gap, between the two left edges.
              final double y = right ? 292 : 292;
              canvas
                ..drawLine(
                  Offset(corner.dx, y),
                  Offset(corner.dx + gap, y),
                  line,
                )
                ..drawLine(
                  Offset(corner.dx, y - 6),
                  Offset(corner.dx, y + 6),
                  line,
                )
                ..drawLine(
                  Offset(corner.dx + gap, y - 6),
                  Offset(corner.dx + gap, y + 6),
                  line,
                );
            }),
          ),
        ),
        _chip('outer 132', Offset(c1.dx - outer + 20, c1.dy - 30)),
        _chip('gap 40', const Offset(38, 304)),
        _chip(
          right ? 'inner 132 − 40 = 92' : 'inner 132',
          Offset(c2.dx + 10, c2.dy + (right ? 40 : 56)),
        ),
      ],
    );
  }

  await pair(
    stage,
    doScene: scene(true),
    dontScene: scene(false),
    doWords: 'One centre: the corners run side by side',
    dontWords: 'Equal radii, two centres: pinched corner',
  );
  await stage.shoot();
}

Widget _chip(String words, Offset at) => Positioned(
  left: at.dx,
  top: at.dy,
  child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: const Color(0xE60F131B),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(words, style: text(14, weight: FontWeight.w600)),
  ),
);

// ------------------------------------------------------------------ groups

Widget _editor(Widget bar) => Stack(
  children: <Widget>[
    const Positioned.fill(child: Landscape(day: true)),
    Positioned(
      left: 22,
      top: 18,
      child: Text(
        'A morning by the mill pond',
        style: text(
          24,
          weight: FontWeight.w700,
          color: const Color(0xFF0B2038),
        ),
      ),
    ),
    Positioned(left: 20, right: 20, top: 100, child: bar),
  ],
);

Future<void> _groups(Stage stage) async {
  GlassToolbarItem item(IconData icon, String name) => GlassToolbarItem(
    icon: Icon(icon),
    semanticsLabel: name,
    onPressed: () {},
  );
  final Widget bar = GlassToolbar(
    children: <GlassToolbarEntry>[
      GlassToolbarGroup(<GlassToolbarItem>[
        item(Icons.arrow_back_rounded, 'Back'),
      ]),
      const GlassToolbarSpacer.flexible(),
      GlassToolbarGroup(<GlassToolbarItem>[
        item(Icons.format_bold_rounded, 'Bold'),
        item(Icons.format_italic_rounded, 'Italic'),
        item(Icons.format_underlined_rounded, 'Underline'),
      ]),
      const GlassToolbarSpacer.fixed(48),
      GlassToolbarGroup(<GlassToolbarItem>[
        item(Icons.image_rounded, 'Add a picture'),
        item(Icons.ios_share_rounded, 'Share'),
      ]),
      const GlassToolbarSpacer.fixed(48),
      GlassToolbarGroup(<GlassToolbarItem>[
        GlassToolbarItem(
          label: 'Done',
          prominent: true,
          sharedBackground: false,
          onPressed: () {},
        ),
      ]),
    ],
  );

  Widget all(List<Widget> over) => Stack(
    children: <Widget>[
      Positioned(
        left: 24,
        top: 24,
        child: Screen(width: 752, height: 230, child: _editor(bar)),
      ),
      ...over,
    ],
  );
  await stage.show(370, all(const <Widget>[]));

  Rect of(IconData first, [IconData? last]) {
    final Rect a = stage.tester.getRect(find.byIcon(first));
    return last == null
        ? a
        : a.expandToInclude(stage.tester.getRect(find.byIcon(last)));
  }

  final Rect format = of(
    Icons.format_bold_rounded,
    Icons.format_underlined_rounded,
  );
  final Rect share = of(Icons.image_rounded, Icons.ios_share_rounded);
  final Rect done = stage.tester.getRect(find.text('Done'));
  final double gap = (format.right + share.left) / 2;

  await stage.show(
    370,
    all(<Widget>[
      Leaders(<List<Offset>>[
        <Offset>[
          Offset(format.center.dx, 272),
          Offset(format.center.dx, format.bottom + 8),
        ],
        <Offset>[Offset(gap, 272), Offset(gap, format.center.dy + 4)],
        <Offset>[
          Offset(done.center.dx, 272),
          Offset(done.center.dx, done.bottom + 18),
        ],
      ]),
      ...note(
        'Belongs together',
        'one piece of glass',
        format.center.dx - 50,
        282,
        align: TextAlign.center,
      ),
      ...note(
        'A gap',
        'a different job',
        gap + 30,
        282,
        align: TextAlign.center,
      ),
      ...note(
        'Main action',
        'on its own, in colour',
        776,
        282,
        align: TextAlign.right,
      ),
    ]),
  );
  await stage.shoot();
}
