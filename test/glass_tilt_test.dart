import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design/src/engine/glass_homography.dart';
import 'package:liquid_glass_design/src/engine/glass_pose.dart';
import 'package:liquid_glass_design/src/engine/glass_render.dart';

import 'glass_engine_test.dart' show at, best, clear, difference, picture, shoot;

// Run it with `flutter test --enable-impeller` too: then the live screen is read, and not the scene.

const GlassTilt plain = GlassTilt(glare: 0);
const Rect box = Rect.fromLTWH(80, 60, 240, 160);

Widget placed(
  GlassTilt? tilt, {
  GlassOpticalSpec spec = clear,
  Widget child = const SizedBox.expand(),
  GlassRendererTier tier = best,
}) => Stack(
  children: <Widget>[
    Positioned.fromRect(
      rect: box,
      child: GlassSurface(
        spec: spec,
        tilt: tilt,
        tierPolicy: GlassTierPolicy(forcedTier: tier),
        borderRadius: 20,
        child: child,
      ),
    ),
  ],
);

RenderGlass glassOf(WidgetTester tester) => tester.allRenderObjects.whereType<RenderGlass>().first;

Future<TestGesture> mouse(WidgetTester tester, Offset to) async {
  final TestGesture g = await tester.createGesture(kind: ui.PointerDeviceKind.mouse);
  await g.addPointer(location: Offset.zero);
  addTearDown(g.removePointer);
  await g.moveTo(to);
  await tester.pumpAndSettle();
  return g;
}

Widget app(Widget child, {bool calm = false}) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: MediaQueryData(disableAnimations: calm),
    child: Center(child: SizedBox(width: 300, height: 200, child: child)),
  ),
);

void main() {
  test('a homography goes there and back, and follows the matrix of the pose', () {
    final GlassPose pose = GlassPose.of(
      tilt: GlassTilt.card,
      size: const Size(300, 200),
      centre: const Offset(150, 100),
      x: 0.8,
      y: -0.6,
      lift: 1,
      push: 0,
    )!;
    final GlassHomography h = GlassHomography.of(pose.matrix);
    final GlassHomography back = h.inverse;
    expect(GlassHomography.perspectiveIn(pose.matrix), isTrue);
    for (final Offset p in const <Offset>[Offset.zero, Offset(300, 0), Offset(40, 170)]) {
      final Offset q = h.at(p);
      expect((q - MatrixUtils.transformPoint(pose.matrix, p)).distance, lessThan(1e-3));
      expect((back.at(q) - p).distance, lessThan(1e-3));
    }
    expect((h * back).at(const Offset(12, 34)).dx, closeTo(12, 1e-6));
    // The side under the pointer goes back, so it looks shorter than the other one.
    final double right = (h.at(const Offset(300, 200)) - h.at(const Offset(300, 0))).distance;
    final double left = (h.at(const Offset(0, 200)) - h.at(Offset.zero)).distance;
    expect(right, lessThan(left));
  });

  test('flat and unlit there is no pose, and small glass turns further than a wide bar', () {
    GlassPose? pose(Size size, [double x = 1]) => GlassPose.of(
      tilt: GlassTilt.card,
      size: size,
      centre: size.center(Offset.zero),
      x: x,
      y: 0,
      lift: 0,
      push: 0,
    );
    expect(pose(const Size(300, 200), 0), isNull);
    final double small = pose(const Size(56, 56))!.normal.dx;
    final double card = pose(const Size(320, 200))!.normal.dx;
    final double bar = pose(const Size(380, 56))!.normal.dx;
    expect(small, greaterThan(card));
    expect(card, greaterThan(bar));
    expect(card, inInclusiveRange(0.17, 0.25));
  });

  testWidgets('at rest a glass with a tilt has the same pixels as one without', (
    WidgetTester tester,
  ) async {
    const GlassOpticalSpec full = GlassOpticalSpec();
    final Uint8List flat = await shoot(tester, placed(null, spec: full));
    final Uint8List rests = await shoot(tester, placed(GlassTilt.card, spec: full));
    expect(glassOf(tester).pose, isNull);
    expect(rests, orderedEquals(flat));
  });

  testWidgets('turned clear glass still shows what is right behind it', (
    WidgetTester tester,
  ) async {
    final Uint8List without = await shoot(tester, const SizedBox.expand());
    await shoot(tester, placed(plain));
    await mouse(tester, box.topRight + const Offset(-10, 10));
    await tester.pump();
    expect(glassOf(tester).pose!.normal.distance, greaterThan(0.1));
    expect(difference(without, await picture(tester)), lessThan(0.005));
  });

  testWidgets('clear glass under a transform with perspective lines up too', (
    WidgetTester tester,
  ) async {
    final Uint8List without = await shoot(tester, const SizedBox.expand());
    final Uint8List with_ = await shoot(
      tester,
      Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.002)
          ..rotateY(0.5)
          ..rotateX(-0.3),
        child: placed(null),
      ),
    );
    // Impeller is up to about a pixel off under a strong perspective from outside.
    expect(difference(without, with_), lessThan(0.01));
  });

  testWidgets('the turned outline is where the glass is drawn', (WidgetTester tester) async {
    const GlassOpticalSpec dark = GlassOpticalSpec(
      blurSigma: 0,
      rimBlurSigma: 0,
      edgeBend: 0,
      reflect: 0,
      prism: 0,
      rimStrength: 0,
      gloss: 0,
      innerDark: 0,
      tint: -1,
      shadowOpacity: 0,
      grainOpacity: 0,
    );
    await shoot(tester, placed(plain, spec: dark));
    await mouse(tester, box.centerRight - const Offset(4, 0));
    await tester.pump();
    final RenderGlass glass = glassOf(tester);
    final Uint8List got = await picture(tester);
    final Matrix4 m = glass.pose!.matrix;
    // The middle of each side, a little in and a little out.
    for (final Offset side in <Offset>[
      Offset(0, box.height / 2),
      Offset(box.width, box.height / 2),
      Offset(box.width / 2, 0),
      Offset(box.width / 2, box.height),
    ]) {
      final Offset seen = MatrixUtils.transformPoint(m, side) + box.topLeft;
      final Offset out = (seen - box.center) / (seen - box.center).distance;
      final Offset inside = seen - out * 2;
      final Offset outside = seen + out * 2;
      expect(at(got, inside.dx, inside.dy), <int>[0, 0, 0], reason: 'inside $side');
      expect(at(got, outside.dx, outside.dy), isNot(<int>[0, 0, 0]), reason: 'outside $side');
    }
  });

  testWidgets('what floats is not cut at the outline, what lies on the face is', (
    WidgetTester tester,
  ) async {
    const Color red = Color(0xFFFF0000);
    // Two strips that reach over the right side, one raised and one on the face.
    Widget strip(double z, double top) => Positioned(
      left: box.width - 20,
      top: top,
      width: 40,
      height: 20,
      child: GlassDepth(
        z: z,
        child: const ColoredBox(color: red),
      ),
    );
    await shoot(
      tester,
      placed(
        plain,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[strip(30, 40), strip(0, 100), const SizedBox.expand()],
        ),
      ),
    );
    await mouse(tester, box.center + const Offset(60, 0));
    await tester.pump();
    final Uint8List got = await picture(tester);
    final Matrix4 m = glassOf(tester).pose!.matrix;
    Offset seen(double x, double y) => MatrixUtils.transformPoint(m, Offset(x, y)) + box.topLeft;
    final Offset raised = seen(box.width + 8, 50);
    final Offset flat = seen(box.width + 8, 110);
    expect(at(got, raised.dx, raised.dy), <int>[255, 0, 0]);
    expect(at(got, flat.dx, flat.dy), isNot(<int>[255, 0, 0]));
  });

  testWidgets('a pointer at the border does not flicker between in and out', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(app(const GlassSurface(tilt: GlassTilt.button, child: SizedBox())));
    // The glass is 300 by 200 from (250, 200).
    for (final Offset edge in const <Offset>[
      Offset(250.5, 300),
      Offset(549.5, 300),
      Offset(400, 200.5),
      Offset(400, 399.5),
      Offset(549.5, 399.5),
    ]) {
      final TestGesture g = await tester.createGesture(kind: ui.PointerDeviceKind.mouse);
      await g.addPointer(location: Offset.zero);
      await g.moveTo(edge);
      double last = glassOf(tester).body.lift;
      // The pointer rests while the glass turns below it: every frame hit tests it again.
      for (int i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final double lift = glassOf(tester).body.lift;
        expect(lift, greaterThanOrEqualTo(last), reason: '$edge left in frame $i');
        last = lift;
      }
      await tester.pumpAndSettle();
      expect(glassOf(tester).body.lift, closeTo(1, 1e-3), reason: '$edge');
      await g.removePointer();
      await tester.pumpAndSettle();
      expect(glassOf(tester).pose, isNull);
    }
  });

  testWidgets('a tap finds what is on a turned card where it is seen', (WidgetTester tester) async {
    int taps = 0;
    final GlobalKey target = GlobalKey();
    await tester.pumpWidget(
      app(
        GlassSurface(
          tilt: GlassTilt.card.copyWith(maxAngle: 0.5, perspective: 0.004),
          child: Align(
            alignment: Alignment.topLeft,
            child: GestureDetector(
              key: target,
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox(width: 30, height: 30),
            ),
          ),
        ),
      ),
    );
    final Offset flat = tester.getCenter(find.byKey(target));
    await mouse(tester, const Offset(545, 395));
    final Offset seen = tester.getCenter(find.byKey(target));
    expect((seen - flat).distance, greaterThan(8));
    await tester.tapAt(seen);
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('the spring settles, asks for no more frames and does not rebuild', (
    WidgetTester tester,
  ) async {
    int builds = 0;
    await tester.pumpWidget(
      app(
        GlassSurface(
          tilt: GlassTilt.card,
          child: Builder(
            builder: (_) {
              builds++;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    final int before = builds;
    final TestGesture g = await mouse(tester, const Offset(520, 380));
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(glassOf(tester).pose, isNotNull);
    await g.moveTo(Offset.zero);
    // It swings past its place before it comes to rest there.
    double least = 0;
    for (int i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      least = least < glassOf(tester).body.turn.dx ? least : glassOf(tester).body.turn.dx;
    }
    expect(least, lessThan(-0.02));
    await tester.pumpAndSettle();
    expect(glassOf(tester).pose, isNull);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(builds, before);
  });

  testWidgets('with reduced motion only the light moves', (WidgetTester tester) async {
    await tester.pumpWidget(
      app(
        const GlassSurface(
          tilt: GlassTilt.card,
          child: Center(child: GlassDepth(z: 60, child: SizedBox(width: 20, height: 20))),
        ),
        calm: true,
      ),
    );
    await mouse(tester, const Offset(520, 380));
    final GlassPose pose = glassOf(tester).pose!;
    expect(pose.matrix, Matrix4.identity());
    expect(pose.eye, isNull);
    expect(pose.glare, greaterThan(0));
    final RenderGlassDepth depth = tester.renderObject(find.byType(GlassDepth));
    expect(depth.transform, Matrix4.identity());
  });

  testWidgets('what floats higher moves further, and lies on the face at rest', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      app(
        const GlassSurface(
          tilt: GlassTilt.card,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              SizedBox(key: Key('face'), width: 10, height: 10),
              GlassDepth(z: 20, child: SizedBox(key: Key('low'), width: 10, height: 10)),
              GlassDepth(z: 60, child: SizedBox(key: Key('high'), width: 10, height: 10)),
            ],
          ),
        ),
      ),
    );
    Offset of(String key) => tester.getCenter(find.byKey(Key(key)));
    expect(of('high'), of('face'));
    await mouse(tester, const Offset(540, 300));
    final double low = (of('low') - of('face')).dx;
    final double high = (of('high') - of('face')).dx;
    // Towards the pointer on the right.
    expect(low, greaterThan(1));
    expect(high, greaterThan(low * 2));
  });

  testWidgets('a finger and the device turn it, a press pushes it down', (
    WidgetTester tester,
  ) async {
    final ValueNotifier<Offset> device = ValueNotifier<Offset>(Offset.zero);
    addTearDown(device.dispose);
    await tester.pumpWidget(
      app(
        GlassSurface(
          tilt: GlassTilt.card.copyWith(device: device),
          child: const SizedBox.expand(),
        ),
      ),
    );
    final TestGesture finger = await tester.startGesture(const Offset(520, 300));
    await tester.pumpAndSettle();
    expect(glassOf(tester).body.turn.dx, greaterThan(0.5));
    expect(glassOf(tester).pose!.raise, lessThan(0));
    await finger.moveTo(const Offset(280, 300));
    await tester.pumpAndSettle();
    expect(glassOf(tester).body.turn.dx, lessThan(-0.5));
    await finger.up();
    await tester.pumpAndSettle();
    expect(glassOf(tester).pose, isNull);
    device.value = const Offset(0, 1);
    await tester.pumpAndSettle();
    expect(glassOf(tester).pose!.normal.dy, greaterThan(0.1));
    device.value = Offset.zero;
    await tester.pumpAndSettle();
    expect(glassOf(tester).pose, isNull);
  });

  testWidgets('inside a GlassMerge it stays flat', (WidgetTester tester) async {
    await tester.pumpWidget(
      app(
        const GlassMerge(
          child: GlassSurface(tilt: GlassTilt.card, child: SizedBox.expand()),
        ),
      ),
    );
    await mouse(tester, const Offset(520, 380));
    expect(glassOf(tester).pose, isNull);
  });

  for (final GlassRendererTier tier in GlassRendererTier.values) {
    testWidgets('turns in a group with the ${tier.name} renderer', (WidgetTester tester) async {
      await shoot(
        tester,
        GlassLayerGroup(
          child: placed(GlassTilt.button, spec: const GlassOpticalSpec(), tier: tier),
        ),
      );
      final TestGesture g = await mouse(tester, box.bottomRight - const Offset(12, 12));
      await g.down(box.bottomRight - const Offset(12, 12));
      await tester.pumpAndSettle();
      await picture(tester);
      expect(glassOf(tester).pose, isNotNull);
      expect(tester.takeException(), isNull);
      await g.up();
      await tester.pumpAndSettle();
    });
  }
}
