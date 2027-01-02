import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design/src/engine/glass_glow.dart';
import 'package:liquid_glass_design/src/engine/glass_render.dart';
// ignore: unnecessary_import
import 'package:liquid_glass_design/src/widgets/glass_neon.dart' show neonWarmUp;

const Color red = Color(0xFFFF0000);
const Color green = Color(0xFF00FF00);
final GlobalKey screen = GlobalKey();

// The glass lies from (150, 100) to (250, 200).
Widget card({GlassTilt? tilt, Widget child = const SizedBox.expand()}) => Positioned(
  left: 150,
  top: 100,
  width: 100,
  height: 100,
  child: GlassSurface(tilt: tilt, borderRadius: 20, child: child),
);

// A light that is not drawn, with its middle at (x, y).
Widget lamp(double x, double y, Color color, {Key? key, double radius = 150}) => Positioned(
  key: key,
  left: x - 5,
  top: y - 5,
  width: 10,
  height: 10,
  child: GlassGlow(color: color, radius: radius),
);

Widget app(List<Widget> children, {bool scope = true, bool calm = false, bool contrast = false}) {
  final Widget scene = GlassScene(
    background: const ColoredBox(color: Color(0xFF202020)),
    child: Stack(children: children),
  );
  return Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: MediaQueryData(disableAnimations: calm, highContrast: contrast),
      child: RepaintBoundary(
        key: screen,
        child: scope ? GlassGlowScope(child: scene) : scene,
      ),
    ),
  );
}

Future<void> show(WidgetTester tester, Widget widget) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 300);
  addTearDown(tester.view.reset);
  await tester.runAsync(GlassShaderRegistry.load);
  await tester.pumpWidget(widget);
  await tester.pumpAndSettle();
}

Future<Uint8List> pixels(WidgetTester tester) async {
  final RenderRepaintBoundary boundary =
      screen.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final ByteData? data = await tester.runAsync<ByteData?>(() async {
    final ui.Image image = await boundary.toImage();
    final ByteData? bytes = await image.toByteData();
    image.dispose();
    return bytes;
  });
  return data!.buffer.asUint8List();
}

// How much more of one channel there is at (x, y) than in [before].
int more(Uint8List now, Uint8List before, int x, int y, [int channel = 0]) =>
    now[(y * 400 + x) * 4 + channel] - before[(y * 400 + x) * 4 + channel];

// The glass itself. The glass of a switch or button has more of them.
RenderGlass glassOf(WidgetTester tester) =>
    tester
            .renderObjectList(find.byElementPredicate((Element e) => e.renderObject is RenderGlass))
            .first
        as RenderGlass;

double level(WidgetTester tester) =>
    GlassGlowScope.maybeOf(tester.element(find.byType(GlassScene)))!.sources.single.glowIntensity;

void main() {
  setUp(GlassShaderRegistry.resetForTesting);

  testWidgets('without a light near, glass keeps its pixels', (WidgetTester tester) async {
    await show(tester, app(<Widget>[card()], scope: false));
    final Uint8List plain = await pixels(tester);
    await show(tester, app(<Widget>[card()]));
    expect(await pixels(tester), plain);
    expect(glassOf(tester).lit, isEmpty);
    // A light that does not reach it.
    await show(tester, app(<Widget>[card(), lamp(390, 10, red, radius: 60)]));
    expect(glassOf(tester).lit, isEmpty);
    final Uint8List far = await pixels(tester);
    for (int y = 100; y < 200; y++) {
      for (int x = 150; x < 250; x++) {
        expect(more(far, plain, x, y), 0);
      }
    }
  });

  testWidgets('the rim that faces a light takes its colour, less from further away', (
    WidgetTester tester,
  ) async {
    await show(tester, app(<Widget>[card()]));
    final Uint8List dark = await pixels(tester);
    final List<int> at = <int>[];
    for (final double x in <double>[135, 100, 60, 20]) {
      await show(tester, app(<Widget>[card(), lamp(x, 150, red)]));
      final Uint8List lit = await pixels(tester);
      at.add(more(lit, dark, 151, 150));
      expect(more(lit, dark, 151, 150, 1), lessThan(10), reason: 'only red');
      expect(
        more(lit, dark, 248, 150),
        lessThan(more(lit, dark, 151, 150) ~/ 3 + 4),
        reason: 'the far side',
      );
      // Nothing outside the glass.
      expect(more(lit, dark, 147, 150), lessThan(3));
    }
    expect(at.first, greaterThan(60));
    for (int i = 1; i < at.length; i++) {
      expect(at[i], lessThan(at[i - 1]));
    }
  });

  testWidgets('colours add up like light', (WidgetTester tester) async {
    await show(tester, app(<Widget>[card()]));
    final Uint8List dark = await pixels(tester);
    await show(tester, app(<Widget>[card(), lamp(120, 150, red), lamp(280, 150, green)]));
    Uint8List lit = await pixels(tester);
    expect(more(lit, dark, 151, 150), greaterThan(more(lit, dark, 151, 150, 1) + 40));
    expect(more(lit, dark, 248, 150, 1), greaterThan(more(lit, dark, 248, 150) + 40));
    await show(tester, app(<Widget>[card(), lamp(120, 150, red), lamp(120, 150, green)]));
    lit = await pixels(tester);
    expect(more(lit, dark, 151, 150), greaterThan(50));
    expect(more(lit, dark, 151, 150, 1), greaterThan(50));
  });

  test('a light fades before it loses its place, so none pops', () {
    GlassLamp at(double x) =>
        (rect: Rect.fromLTWH(x, 150, 0, 0), color: red, intensity: 1, reach: 300);
    const Rect glass = Rect.fromLTWH(150, 100, 100, 100);
    List<double>? before;
    // Seven lights, one of which comes closer than all of them.
    for (double x = -160; x < 140; x += 0.5) {
      final List<GlassLit> lit = glassLit(
        <GlassLamp>[for (int i = 0; i < 6; i++) at(40 + i * 8), at(x)],
        toLocal: (Offset p) => p,
        shapes: <Rect>[glass],
      );
      expect(lit.length, lessThanOrEqualTo(glassMostLamps));
      final List<double> sum = <double>[lit.fold(0, (double s, GlassLit l) => s + l.red)];
      if (before != null) expect((sum.single - before.single).abs(), lessThan(0.15));
      before = sum;
    }
  });

  testWidgets('a light moves with a scroll view, without a rebuild', (WidgetTester tester) async {
    final ScrollController scroll = ScrollController();
    addTearDown(scroll.dispose);
    int builds = 0;
    await show(
      tester,
      app(<Widget>[
        card(
          child: Builder(
            builder: (BuildContext context) {
              builds++;
              return const SizedBox.expand();
            },
          ),
        ),
        Positioned(
          left: 60,
          top: 0,
          width: 40,
          height: 300,
          child: SingleChildScrollView(
            controller: scroll,
            child: const Column(
              children: <Widget>[
                SizedBox(height: 180),
                GlassGlow(color: red, child: SizedBox.square(dimension: 20)),
                SizedBox(height: 600),
              ],
            ),
          ),
        ),
      ]),
    );
    final int built = builds;
    final double before = glassOf(tester).lit.single.at.dy;
    scroll.jumpTo(50);
    await tester.pump();
    expect(glassOf(tester).lit.single.at.dy, closeTo(before - 50, 0.01));
    expect(builds, built);
    // Scrolled out of sight, it is gone.
    scroll.jumpTo(320);
    await tester.pump();
    expect(glassOf(tester).lit, isEmpty);
  });

  testWidgets('at rest nothing asks for frames', (WidgetTester tester) async {
    await show(
      tester,
      app(<Widget>[card(), const Positioned(left: 20, top: 130, child: NeonText('Hi'))]),
    );
    expect(glassOf(tester).lit, hasLength(1));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  test('warming up dips twice and never flashes three times in a second', () {
    final List<double> way = <double>[for (int i = 0; i <= 140; i++) neonWarmUp(i / 100)];
    final List<int> peaks = <int>[
      for (int i = 1; i < way.length - 1; i++)
        if (way[i] > way[i - 1] && way[i] >= way[i + 1] && way[i] < 1) i,
    ];
    expect(peaks, hasLength(2));
    expect(peaks[1] - peaks[0], greaterThan(34));
    expect(way.first, 0);
    expect(way.last, 1);
  });

  for (final bool calm in <bool>[false, true]) {
    testWidgets('turning on ${calm ? 'only fades with reduced motion' : 'warms up'}', (
      WidgetTester tester,
    ) async {
      Widget neon(bool on) => app(<Widget>[NeonText('Hi', on: on)], calm: calm);
      await show(tester, neon(false));
      expect(level(tester), 0);
      await tester.pumpWidget(neon(true));
      final List<double> way = <double>[];
      for (int i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        way.add(level(tester));
      }
      expect(way.last, 1);
      expect(way[2], lessThan(1));
      final int dips = <int>[
        for (int i = 1; i < way.length; i++)
          if (way[i] < way[i - 1] - 1e-6) i,
      ].length;
      expect(dips, calm ? 0 : greaterThan(0));
    });
  }

  testWidgets('a light that is removed dies down, and then nothing asks for frames', (
    WidgetTester tester,
  ) async {
    await show(tester, app(<Widget>[card(), lamp(120, 150, red)]));
    final double full = glassOf(tester).lit.single.red;
    await tester.pumpWidget(app(<Widget>[card()]));
    expect(glassOf(tester).lit.single.red, closeTo(full, 0.01));
    // The dying starts with the next frame.
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 100));
    expect(glassOf(tester).lit.single.red, inExclusiveRange(0, full * 0.6));
    await tester.pump(const Duration(milliseconds: 150));
    expect(glassOf(tester).lit, isEmpty);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a scope that goes while a light dies leaves nothing running', (
    WidgetTester tester,
  ) async {
    await show(tester, app(<Widget>[card(), lamp(120, 150, red)]));
    glassOf(tester).lit;
    await tester.pumpWidget(app(<Widget>[card()]));
    await tester.pumpWidget(const SizedBox());
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('screen readers read neon once, as text', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await show(tester, app(<Widget>[const NeonText('Open late')]));
    expect(find.bySemanticsLabel('Open late'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('neon inside glass lights it from within', (WidgetTester tester) async {
    await show(tester, app(<Widget>[card()]));
    final Uint8List dark = await pixels(tester);
    await show(
      tester,
      app(<Widget>[
        card(
          child: const Center(
            child: GlassGlow(color: red, child: SizedBox.square(dimension: 10)),
          ),
        ),
      ]),
    );
    expect(glassOf(tester).lit.single.within, 1);
    final Uint8List lit = await pixels(tester);
    for (final (int x, int y) in <(int, int)>[(151, 150), (248, 150), (200, 101), (200, 198)]) {
      expect(more(lit, dark, x, y), greaterThan(30));
    }
  });

  testWidgets('turned glass is lit, and high contrast is not', (WidgetTester tester) async {
    final List<Widget> lamps = <Widget>[lamp(120, 150, red)];
    await show(tester, app(<Widget>[card(tilt: GlassTilt.card)]));
    final TestGesture mouse = await tester.createGesture(kind: ui.PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(const Offset(240, 150));
    await tester.pumpAndSettle();
    final Uint8List dark = await pixels(tester);
    await tester.pumpWidget(app(<Widget>[card(tilt: GlassTilt.card), ...lamps]));
    await tester.pumpAndSettle();
    expect(glassOf(tester).pose, isNotNull);
    expect(glassOf(tester).lit, hasLength(1));
    final Uint8List lit = await pixels(tester);
    expect(<int>[
      for (int x = 145; x < 160; x++) more(lit, dark, x, 150),
    ], contains(greaterThan(50)));
    await show(tester, app(<Widget>[card(), ...lamps], contrast: true));
    expect(glassOf(tester).lit, isEmpty);
  });

  testWidgets('merged glass has one lit rim', (WidgetTester tester) async {
    Widget drops() => const Positioned(
      left: 120,
      top: 100,
      child: GlassMerge(
        child: Row(
          children: <Widget>[
            GlassSurface(borderRadius: 40, child: SizedBox.square(dimension: 80)),
            SizedBox(width: 6),
            GlassSurface(borderRadius: 40, child: SizedBox.square(dimension: 80)),
          ],
        ),
      ),
    );
    await show(tester, app(<Widget>[drops()]));
    final Uint8List dark = await pixels(tester);
    await show(tester, app(<Widget>[drops(), lamp(90, 140, red), lamp(320, 140, green)]));
    final Uint8List lit = await pixels(tester);
    expect(more(lit, dark, 121, 140), greaterThan(50));
    expect(more(lit, dark, 284, 140, 1), greaterThan(50));
    expect(more(lit, dark, 117, 140), lessThan(3));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
