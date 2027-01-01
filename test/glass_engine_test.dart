import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design/src/engine/glass_lens.dart';
import 'package:liquid_glass_design/src/engine/glass_render.dart';
import 'package:liquid_glass_design/src/engine/glass_shadow_cache.dart';
import 'package:liquid_glass_design/src/motion/glass_body.dart';

// Run it with `flutter test --enable-impeller` too: then the live screen is read, and not the scene.

const GlassOpticalSpec clear = GlassOpticalSpec(
  blurSigma: 0,
  rimBlurSigma: 0,
  edgeBend: 0,
  reflect: 0,
  prism: 0,
  rimStrength: 0,
  gloss: 0, //
  innerDark: 0,
  tint: 0,
  shadowOpacity: 0,
  grainOpacity: 0,
);
const GlassRendererTier best = GlassRendererTier.impellerShader;
const Color _white = Color(0xFFFFFFFF);
final GlobalKey screen = GlobalKey();

class Stripes extends CustomPainter {
  const Stripes();
  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 20; i++) {
      for (int j = 0; j < 15; j++) {
        canvas.drawRect(
          Rect.fromLTWH(i * 20.0, j * 20.0, 20, 20),
          Paint()..color = Color.fromARGB(255, (i * 53) % 256, (j * 71) % 256, (i * j * 37) % 256),
        );
      }
    }
  }

  @override
  bool shouldRepaint(Stripes old) => false;
}

class Plain extends CustomPainter {
  const Plain();
  @override
  void paint(Canvas canvas, Size size) => canvas.drawColor(const Color(0xFFB4B4B4), BlendMode.src);

  @override
  bool shouldRepaint(Plain old) => false;
}

class TwoColours extends CustomPainter {
  const TwoColours();
  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawRect(const Rect.fromLTWH(0, 0, 100, 300), Paint()..color = const Color(0xFF00FF00))
      ..drawRect(const Rect.fromLTWH(100, 0, 300, 300), Paint()..color = const Color(0xFFFF0000));
  }

  @override
  bool shouldRepaint(TwoColours old) => false;
}

Widget glass({GlassOpticalSpec spec = clear, Widget child = const SizedBox.expand()}) =>
    GlassSurface(
      spec: spec,
      tierPolicy: const GlassTierPolicy(forcedTier: best),
      borderRadius: 20,
      child: child,
    );

Future<Uint8List> shoot(
  WidgetTester tester,
  Widget child, {
  CustomPainter behind = const Stripes(),
}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(800, 600);
  addTearDown(tester.view.reset);
  await tester.runAsync(GlassShaderRegistry.load);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(devicePixelRatio: 2, size: Size(400, 300)),
        child: RepaintBoundary(
          key: screen,
          child: GlassScene(
            background: CustomPaint(painter: behind, size: Size.infinite),
            child: SizedBox.expand(child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return picture(tester);
}

Future<Uint8List> picture(WidgetTester tester) async => (await tester.runAsync(() async {
  final RenderRepaintBoundary b =
      screen.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final ui.Image image = await b.toImage(pixelRatio: 2);
  return (await image.toByteData())!.buffer.asUint8List();
}))!;

/// The share of pixels that differ by more than a rounding error.
double difference(Uint8List a, Uint8List b) {
  int off = 0;
  for (int i = 0; i < a.length; i += 4) {
    if ((a[i] - b[i]).abs() > 12 ||
        (a[i + 1] - b[i + 1]).abs() > 12 ||
        (a[i + 2] - b[i + 2]).abs() > 12) {
      off++;
    }
  }
  return off / (a.length / 4);
}

List<int> at(Uint8List p, double x, double y) {
  final int i = ((y * 2).round() * 800 + (x * 2).round()) * 4;
  return p.sublist(i, i + 3);
}

void main() {
  group('clear glass shows what is right behind it', () {
    final ScrollController scroll = ScrollController();
    final Map<String, Widget> places = <String, Widget>{
      'at the corner': Stack(
        children: <Widget>[Positioned(left: 0, top: 0, width: 160, height: 90, child: glass())],
      ),
      'somewhere else': Stack(
        children: <Widget>[Positioned(left: 190, top: 130, width: 160, height: 90, child: glass())],
      ),
      'scaled': Stack(
        children: <Widget>[
          Positioned(
            left: 150,
            top: 80,
            width: 120,
            height: 90,
            child: Transform.scale(scale: 1.5, child: glass()),
          ),
        ],
      ),
      'turned': Stack(
        children: <Widget>[
          Positioned(
            left: 130,
            top: 90,
            width: 160,
            height: 90,
            child: Transform.rotate(angle: 0.5, child: glass()),
          ),
        ],
      ),
      'in a list': ListView(
        controller: scroll,
        children: <Widget>[
          const SizedBox(height: 200),
          SizedBox(height: 90, child: RepaintBoundary(child: glass())),
          const SizedBox(height: 600),
        ],
      ),
    };
    places.forEach((String name, Widget child) {
      testWidgets(name, (WidgetTester tester) async {
        final Uint8List without = await shoot(tester, const SizedBox.expand());
        final Uint8List with_ = await shoot(tester, child);
        final GlassRendererTier tier = tester.allRenderObjects.whereType<RenderGlass>().first.tier;
        expect(tier, ui.ImageFilter.isShaderFilterSupported ? best : GlassRendererTier.sceneShader);
        expect(difference(without, with_), lessThan(0.01));
        if (name == 'in a list') {
          scroll.jumpTo(130);
          await tester.pump();
          expect(difference(without, await picture(tester)), lessThan(0.01));
        }
      });
    });
  });

  testWidgets('over one colour there is one colour, up to the edge', (WidgetTester tester) async {
    final Uint8List got = await shoot(
      tester,
      Center(
        child: SizedBox(
          width: 200,
          height: 120,
          child: glass(
            spec: clear.copyWith(blurSigma: 14, edgeBend: 60, edgeWidth: 30, clearWidth: 50),
          ),
        ),
      ),
      behind: const Plain(),
    );
    // A row and a column through the middle, in from just behind the smooth edge.
    final Set<int> seen = <int>{
      for (int x = 204; x < 596; x++) got[(300 * 800 + x) * 4 + 1],
      for (int y = 184; y < 416; y++) got[(y * 800 + 400) * 4 + 1],
    };
    expect(seen.reduce(math.min), greaterThan(178), reason: '$seen');
    expect(seen.reduce(math.max), lessThan(182), reason: '$seen');
  });

  testWidgets('the rim shows what lies further inside', (WidgetTester tester) async {
    final Widget child = Stack(
      children: <Widget>[
        Positioned(
          left: 60,
          top: 50,
          width: 300,
          height: 200, //
          child: glass(spec: clear.copyWith(edgeBend: 120, edgeWidth: 60)),
        ),
      ],
    );
    final Uint8List p = await shoot(tester, child, behind: const TwoColours());
    expect(at(p, 40, 150), <int>[0, 255, 0], reason: 'outside nothing changes');
    expect(at(p, 62, 150).first, greaterThan(200), reason: 'the rim is bent inwards');
    expect(at(p, 98, 150)[1], greaterThan(200), reason: 'the flat face is not');
  });

  testWidgets('shadows of a group never fall on its glass', (WidgetTester tester) async {
    Widget two(bool both) => GlassLayerGroup(
      child: Stack(
        children: <Widget>[
          Positioned(left: 30, top: 60, width: 150, height: 150, child: glass()),
          if (both)
            Positioned(
              left: 200,
              top: 60,
              width: 150,
              height: 150, //
              child: glass(spec: clear.copyWith(shadowOpacity: 1, shadowSize: 160)),
            ),
        ],
      ),
    );
    final List<int> alone = at(await shoot(tester, two(false)), 110, 130);
    final Uint8List both = await shoot(tester, two(true));
    if (!ui.ImageFilter.isShaderFilterSupported) expect(at(both, 110, 130), alone);
    expect(
      at(both, 190, 130).reduce((int a, int b) => a + b),
      lessThan(at(await shoot(tester, two(false)), 190, 130).reduce((int a, int b) => a + b)),
    );
  });

  testWidgets('glass of a group over one colour keeps it up to the edge', (
    WidgetTester tester,
  ) async {
    final GlassOpticalSpec soft = clear.copyWith(
      blurSigma: 14,
      rimBlurSigma: 6,
      edgeBend: 60,
      reflect: 0.2,
    );
    await shoot(
      tester,
      GlassLayerGroup(
        child: Stack(
          children: <Widget>[
            Positioned(left: 20, top: 60, width: 170, height: 120, child: glass(spec: soft)),
            Positioned(left: 210, top: 60, width: 170, height: 120, child: glass(spec: soft)),
          ],
        ),
      ),
      behind: const Plain(),
    );
    // The second picture is the one with a shared copy: it goes by the order of the first.
    final Uint8List got = await picture(tester);
    for (int x = 44; x < 376; x++) {
      expect(at(got, x.toDouble(), 120)[1], closeTo(180, 2), reason: 'at $x');
    }
  });

  testWidgets('glass of a group that lies on other glass shows it', (WidgetTester tester) async {
    final GlassOpticalSpec dark = clear.copyWith(tint: -0.8);
    await shoot(
      tester,
      GlassLayerGroup(
        child: Stack(
          children: <Widget>[
            Positioned(left: 20, top: 60, width: 150, height: 120, child: glass(spec: dark)),
            Positioned(left: 200, top: 60, width: 150, height: 120, child: glass()),
            Positioned(left: 100, top: 90, width: 60, height: 60, child: glass()),
          ],
        ),
      ),
      behind: const Plain(),
    );
    // The scene path only reads the background, so there is nothing to see there.
    final int seen = at(await picture(tester), 130, 120)[1];
    if (ui.ImageFilter.isShaderFilterSupported) expect(seen, lessThan(60));
  });

  // A look with nothing but a strong shadow.
  final GlassOpticalSpec shaded = clear.copyWith(
    shadowOpacity: 0.8,
    shadowSize: 160,
    shadowOffsetY: 100,
  );

  testWidgets('hidden glass of a group throws no shadow', (WidgetTester tester) async {
    final Uint8List bare = await shoot(tester, const SizedBox.expand(), behind: const Plain());
    final Widget hidden = SizedBox(width: 150, height: 100, child: glass(spec: shaded));
    for (final Widget child in <Widget>[
      Offstage(child: hidden),
      Opacity(opacity: 0, child: hidden),
      Visibility.maintain(visible: false, child: hidden),
    ]) {
      await shoot(
        tester,
        GlassLayerGroup(child: Center(child: child)),
        behind: const Plain(),
      );
      expect(difference(bare, await picture(tester)), 0, reason: '$child');
    }
  });

  testWidgets('a clip inside a group cuts the shadow', (WidgetTester tester) async {
    await shoot(
      tester,
      GlassLayerGroup(
        child: Center(
          child: ClipRect(
            child: SizedBox(
              width: 200,
              height: 120,
              child: Center(
                child: SizedBox(width: 160, height: 100, child: glass(spec: shaded)),
              ),
            ),
          ),
        ),
      ),
      behind: const Plain(),
    );
    final Uint8List got = await picture(tester);
    expect(at(got, 200, 206)[1], lessThan(170), reason: 'inside the clip there is a shadow');
    expect(at(got, 200, 214)[1], 180, reason: 'and none outside of it');
    expect(at(got, 96, 150)[1], 180);
  });

  final Map<String, Widget Function(Widget)> apart = <String, Widget Function(Widget)>{
    'faded': (Widget child) => Opacity(opacity: 0.6, child: child),
    'fading': (Widget child) =>
        FadeTransition(opacity: const AlwaysStoppedAnimation<double>(0.6), child: child),
    'colour filtered': (Widget child) => ColorFiltered(
      colorFilter: const ColorFilter.mode(Color(0x01000000), BlendMode.srcATop),
      child: child,
    ),
    'blurred': (Widget child) =>
        ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: 0.1, sigmaY: 0.1), child: child),
    'masked': (Widget child) => ShaderMask(
      shaderCallback: (Rect r) =>
          ui.Gradient.linear(r.topLeft, r.bottomRight, <Color>[_white, _white]),
      blendMode: BlendMode.dstIn,
      child: child,
    ),
  };
  apart.forEach((String name, Widget Function(Widget) wrap) {
    testWidgets('glass of a group that is $name draws no shifted shape', (
      WidgetTester tester,
    ) async {
      await shoot(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            height: 200,
            child: wrap(
              GlassLayerGroup(
                child: Stack(
                  children: <Widget>[
                    Positioned(
                      left: 20,
                      top: 20,
                      width: 260,
                      height: 100,
                      child: glass(spec: shaded),
                    ),
                    Positioned(
                      left: 20,
                      top: 140,
                      width: 100,
                      height: 40,
                      child: glass(spec: shaded),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        behind: const Plain(),
      );
      // Clear glass over one colour shows that colour: a shifted lens shows its shadow instead.
      final Uint8List got = await picture(tester);
      for (int x = 90; x < 310; x += 10) {
        for (int y = 90; y < 150; y += 10) {
          expect(at(got, x.toDouble(), y.toDouble())[1], closeTo(180, 12), reason: 'at $x $y');
        }
      }
    });
  });

  testWidgets('the stretched picture of a shadow looks like the shader', (
    WidgetTester tester,
  ) async {
    GlassShadowCache.clear();
    final Uint8List first = await shoot(
      tester,
      GlassLayerGroup(
        child: Stack(
          children: <Widget>[
            Positioned(left: 20, top: 20, width: 240, height: 120, child: glass(spec: shaded)),
            Positioned(left: 290, top: 40, width: 60, height: 60, child: glass(spec: shaded)),
          ],
        ),
      ),
      behind: const Plain(),
    );
    // The first frame ran the shader. The pictures come a little later.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    final Uint8List then = await picture(tester);
    expect(GlassShadowCache.length, ui.ImageFilter.isShaderFilterSupported ? greaterThan(0) : 0);
    int worst = 0;
    for (int i = 0; i < first.length; i++) {
      worst = math.max(worst, (first[i] - then[i]).abs());
    }
    expect(worst, lessThan(8));
  });

  test('a lens knows where a turned, scaled and moved glass is on the screen', () {
    final GlassPlacement p = GlassPlacement.of(
      Matrix4.translationValues(100, 40, 0)
        ..rotateZ(0.7)
        ..scaleByDouble(1.5, 1.5, 1, 1),
      3,
    );
    expect(p.scale, closeTo(4.5, 1e-9));
    final Offset there = p.at(const Offset(12, 34));
    expect((p.inverse.at(there) - const Offset(12, 34)).distance, lessThan(1e-9));
    final List<double> u =
        GlassLens(
          spec: clear,
          size: const Size(200, 100),
          body: GlassBody(),
          radius: 20,
          cornerExponent: 5, //
        ).uniforms(
          toFragments: p,
          toPicture: p,
          picture: const Size(1, 1),
          pixel: 1,
          pictureBlur: 0,
          light: Offset.zero,
        );
    expect(u.length, 58, reason: 'as many as liquid_glass_design_surface.frag has');
    expect(Offset(u[2], u[3]), p.at(const Offset(100, 50)));
  });

  test('pulled glass stretches, follows and swings back', () {
    final GlassBody body = GlassBody()..size = const Size(300, 200);
    void run(double seconds) {
      for (double t = 0; t < seconds; t += 1 / 60) {
        body.step(1 / 60);
      }
    }

    body
      ..press(const Offset(10, 10))
      ..pull(const Offset(200, 0));
    run(1);
    expect(body.shift.dx, closeTo(200 * 520 / 720, 2));
    expect(body.scaleX, greaterThan(1.05));
    expect(body.scaleY, lessThan(1));
    body.release();
    run(6);
    expect(body.isSettled, isTrue);
    expect(body.shift, Offset.zero);
    body.hoverOver(const Offset(300, 100), by: 8, grow: 0.02);
    run(3);
    expect(body.shift.dx, closeTo(8, 0.1));
    expect(body.scaleX, closeTo(1.02, 0.001));
  });
}
