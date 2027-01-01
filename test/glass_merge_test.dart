import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design/src/engine/glass_merge.dart';
import 'package:liquid_glass_design/src/engine/glass_merge_model.dart';
import 'package:liquid_glass_design/src/engine/glass_render.dart';

// Run it with `flutter test --enable-impeller` too.

// White glass and nothing else, so that a pixel says whether there is glass.
const GlassOpticalSpec white = GlassOpticalSpec(
  blurSigma: 0,
  rimBlurSigma: 0,
  edgeBend: 0,
  reflect: 0,
  prism: 0,
  rimStrength: 0,
  gloss: 0,
  innerDark: 0,
  tint: 1,
  shadowOpacity: 0,
  grainOpacity: 0,
);

final GlobalKey screen = GlobalKey();

class Black extends CustomPainter {
  const Black();
  @override
  void paint(Canvas canvas, Size size) => canvas.drawColor(const Color(0xFF000000), BlendMode.src);
  @override
  bool shouldRepaint(Black old) => false;
}

Widget box(double x, double y, {double side = 60, Object? id, Object? union, Color? tint}) =>
    Positioned(
      key: id == null ? null : ValueKey<Object>(id),
      left: x,
      top: y,
      child: GlassSurface(
        spec: white,
        glassId: id,
        glassUnion: union,
        tint: tint,
        borderRadius: side / 2,
        cornerExponent: 2,
        child: SizedBox.square(dimension: side),
      ),
    );

Widget app(Widget child, {bool calm = false, bool contrast = false}) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: MediaQueryData(
      size: const Size(400, 300),
      disableAnimations: calm,
      highContrast: contrast,
    ),
    child: RepaintBoundary(
      key: screen,
      child: GlassScene(
        background: const CustomPaint(painter: Black(), size: Size.infinite),
        child: SizedBox.expand(child: child),
      ),
    ),
  ),
);

Widget merge(List<Widget> children, {double spacing = 30}) => GlassMerge(
  spacing: spacing,
  spec: white,
  child: Stack(children: children),
);

Future<void> show(
  WidgetTester tester,
  Widget child, {
  bool calm = false,
  bool contrast = false,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 300);
  addTearDown(tester.view.reset);
  await tester.runAsync(GlassShaderRegistry.load);
  await tester.pumpWidget(app(child, calm: calm, contrast: contrast));
  await tester.pump();
}

/// The colour at a point of the screen.
Future<Color> pixel(WidgetTester tester, double x, double y) async {
  final Uint8List bytes = (await tester.runAsync(() async {
    final RenderRepaintBoundary b =
        screen.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await b.toImage();
    final Uint8List data = (await image.toByteData())!.buffer.asUint8List();
    image.dispose();
    return data;
  }))!;
  final int i = (y.round() * 400 + x.round()) * 4;
  return Color.fromARGB(255, bytes[i], bytes[i + 1], bytes[i + 2]);
}

RenderGlassMerge merged(WidgetTester tester) =>
    tester.allRenderObjects.whereType<RenderGlassMerge>().first;

GlassMergeShape shape(double x, double y, {double side = 60}) =>
    GlassMergeShape(rect: Rect.fromLTWH(x, y, side, side), radius: side / 2);

void settle(GlassMergeModel model) {
  for (int i = 0; i < 600 && !model.isSettled; i++) {
    model.step(1 / 60);
  }
  expect(model.isSettled, isTrue);
}

void main() {
  group('how shapes move', () {
    GlassMergeModel model() => GlassMergeModel()
      ..spacing = 20
      ..sync(<Object, GlassMergeShape>{'a': shape(0, 0)});

    test('the first ones are just there', () {
      final GlassMergeModel m = model();
      expect(m.isSettled, isTrue);
      expect(m.blobs.single.rect, const Rect.fromLTWH(0, 0, 60, 60));
    });

    test('a new one beside another grows out of it', () {
      final GlassMergeModel m = model()
        ..sync(<Object, GlassMergeShape>{'a': shape(0, 0), 'b': shape(70, 0)});
      expect(m.blobs.last.rect.center, const Offset(30, 30));
      expect(m.blobs.last.alpha, 1);
      expect(m.follow('b')!.opacity, 0);
      settle(m);
      expect(m.blobs.last.rect, const Rect.fromLTWH(70, 0, 60, 60));
      expect(m.follow('b'), (shift: Offset.zero, scale: 1.0, opacity: 1.0));
    });

    test('a whole row grows out of one', () {
      final GlassMergeModel m = model()
        ..sync(<Object, GlassMergeShape>{'a': shape(0, 0), 'c': shape(140, 0), 'b': shape(70, 0)});
      expect(
        <Offset>{for (final GlassBlob b in m.blobs) b.rect.center},
        <Offset>{const Offset(30, 30)},
      );
    });

    test('a new one far off materializes where it is', () {
      final GlassMergeModel m = model()
        ..sync(<Object, GlassMergeShape>{'a': shape(0, 0), 'b': shape(200, 0)});
      expect((m.blobs.last.rect.center - const Offset(230, 30)).distance, lessThan(1e-9));
      expect(m.blobs.last.alpha, 0);
      settle(m);
      expect(m.blobs.last.alpha, 1);
    });

    test('one that goes melts into its neighbour', () {
      final GlassMergeModel m = model()
        ..sync(<Object, GlassMergeShape>{'a': shape(0, 0), 'b': shape(70, 0)});
      settle(m);
      m.sync(<Object, GlassMergeShape>{'a': shape(0, 0)});
      expect(m.blobs.length, 2);
      m.step(0.1);
      expect(m.blobs.last.rect.center.dx, inExclusiveRange(30, 100));
      settle(m);
      expect(m.blobs.length, 1);
    });

    test('a jump flows, a small move is followed, and the way can change', () {
      final GlassMergeModel m = model()..sync(<Object, GlassMergeShape>{'a': shape(10, 0)});
      expect(m.blobs.single.rect.left, 10);
      m.sync(<Object, GlassMergeShape>{'a': shape(200, 0)});
      expect(m.blobs.single.rect.left, 10);
      for (int i = 0; i < 8; i++) {
        m.step(1 / 60);
      }
      final double on = m.blobs.single.rect.left;
      expect(on, inExclusiveRange(10, 200));
      m.sync(<Object, GlassMergeShape>{'a': shape(10, 0)});
      expect(m.blobs.single.rect.left, on, reason: 'no jump when it turns round');
      settle(m);
      expect(m.blobs.single.rect.left, 10);
    });

    test('with animations off nothing moves', () {
      final GlassMergeModel m = model()
        ..sync(<Object, GlassMergeShape>{'b': shape(70, 0)}, calm: true);
      expect(m.isSettled, isTrue);
      expect(m.blobs.single.rect.left, 70);
      expect(m.blobs.single.alpha, 1);
    });
  });

  group('on the screen', () {
    testWidgets('shapes within the spacing are one, further ones are not', (
      WidgetTester tester,
    ) async {
      await show(tester, merge(<Widget>[box(40, 40), box(112, 40)]));
      expect((await pixel(tester, 106, 70)).r, 1, reason: 'a neck joins them');
      expect((await pixel(tester, 106, 42)).r, 0, reason: 'and it is narrower than they are');
      expect((await pixel(tester, 106, 30)).r, 0);
      await tester.pumpWidget(app(merge(<Widget>[box(40, 40), box(152, 40)])));
      await tester.pumpAndSettle();
      expect((await pixel(tester, 126, 70)).r, 0);
      expect((await pixel(tester, 70, 70)).r, 1);
      expect((await pixel(tester, 182, 70)).r, 1);
    });

    testWidgets('a union is one shape however far apart', (WidgetTester tester) async {
      await show(tester, merge(<Widget>[box(40, 40, union: 'u'), box(240, 40, union: 'u')]));
      expect((await pixel(tester, 170, 70)).r, 1);
      expect(merged(tester).drawn.single.rect, const Rect.fromLTRB(40, 40, 300, 100));
    });

    testWidgets('eight are drawn in one pass, and no more than twelve', (
      WidgetTester tester,
    ) async {
      await show(tester, merge(<Widget>[for (int i = 0; i < 8; i++) box(i * 48, 20, side: 40)]));
      expect(merged(tester).drawn.length, 8);
      await tester.pumpWidget(
        app(merge(<Widget>[for (int i = 0; i < 14; i++) box(i % 7 * 56, i ~/ 7 * 90, side: 40)])),
      );
      await tester.pumpAndSettle();
      expect(merged(tester).drawn.length, GlassMergeHost.most);
      // The ones beyond are glass of their own.
      expect((await pixel(tester, 6 * 56 + 20, 90 + 20)).r, 1);
    });

    testWidgets('a new one grows, and then no frame is asked for', (WidgetTester tester) async {
      await show(tester, merge(<Widget>[box(40, 40, id: 'a')]));
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(app(merge(<Widget>[box(40, 40, id: 'a'), box(112, 40, id: 'b')])));
      expect((await pixel(tester, 142, 70)).r, 0, reason: 'not there yet');
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpAndSettle();
      expect((await pixel(tester, 142, 70)).r, 1);
      expect(tester.binding.hasScheduledFrame, isFalse);

      // It goes again, and melts back.
      await tester.pumpWidget(app(merge(<Widget>[box(40, 40, id: 'a')])));
      await tester.pump(const Duration(milliseconds: 20));
      expect(merged(tester).drawn.length, 2);
      await tester.pumpAndSettle();
      expect(merged(tester).drawn.length, 1);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('with animations off it is there at once', (WidgetTester tester) async {
      await show(tester, merge(<Widget>[box(40, 40)]), calm: true);
      await tester.pumpWidget(app(merge(<Widget>[box(40, 40), box(112, 40)]), calm: true));
      expect((await pixel(tester, 142, 70)).r, 1);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('with high contrast every piece is on its own', (WidgetTester tester) async {
      await show(tester, merge(<Widget>[box(40, 40), box(112, 40)]), contrast: true);
      expect(merged(tester).drawn, isEmpty);
      expect((await pixel(tester, 106, 70)).r, 0);
      expect((await pixel(tester, 142, 70)).r, greaterThan(0));
    });

    testWidgets('a tint colours single and merged glass', (WidgetTester tester) async {
      const Color blue = Color(0xFF0000FF);
      await show(tester, Stack(children: <Widget>[box(40, 40, tint: blue)]));
      final Color alone = await pixel(tester, 70, 70);
      expect(alone.b, greaterThan(alone.r + 0.5));
      await tester.pumpWidget(app(merge(<Widget>[box(40, 40, tint: blue)])));
      await tester.pumpAndSettle();
      final Color together = await pixel(tester, 70, 70);
      expect((together.r - alone.r).abs() + (together.b - alone.b).abs(), lessThan(0.04));
    });

    testWidgets('a forced blur takes the tint too', (WidgetTester tester) async {
      await show(
        tester,
        const Center(
          child: GlassSurface(
            tint: Color(0xFF0000FF),
            tierPolicy: GlassTierPolicy(forcedTier: GlassRendererTier.fastFallback),
            child: SizedBox.square(dimension: 100),
          ),
        ),
      );
      final Color got = await pixel(tester, 200, 150);
      expect(got.b, greaterThan(got.r + 0.5));
    });
  });

  test('text on a tint reads', () {
    double contrast(Color a, Color b) {
      final double x = a.computeLuminance() + 0.05;
      final double y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    for (final int c in <int>[0xFF007AFF, 0xFF34C759, 0xFFFF9500, 0xFFFFD60A, 0xFF5E5CE6]) {
      final Color solid = glassSolidTint(Color(c));
      expect(contrast(solid, glassInk(Color(c))), greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets('text on tinted glass is white or black by itself', (WidgetTester tester) async {
    Color? ink;
    Widget on(Color? tint) => app(
      GlassSurface(
        tint: tint,
        child: Builder(
          builder: (BuildContext context) {
            ink = DefaultTextStyle.of(context).style.color;
            return const SizedBox.square(dimension: 40);
          },
        ),
      ),
    );
    await tester.pumpWidget(on(const Color(0xFF002060)));
    expect(ink, const Color(0xFFFFFFFF));
    await tester.pumpWidget(on(const Color(0xFFFFD60A)));
    expect(ink, const Color(0xFF000000));
    await tester.pumpWidget(on(const Color(0x22FFD60A)));
    expect(ink, isNull, reason: 'a light tint changes nothing');
  });

  testWidgets('a popover opens beside its anchor and closes', (WidgetTester tester) async {
    await show(
      tester,
      Navigator(
        onGenerateRoute: (_) => PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => Align(
            alignment: Alignment.topCenter,
            child: AppleTheme(
              data: AppleThemeData.dark(),
              child: Builder(
                builder: (BuildContext context) => GestureDetector(
                  onTap: () => showGlassPopover<void>(
                    context: context,
                    builder: (_) => const Text('Details'),
                  ),
                  child: const SizedBox(width: 80, height: 30, child: Text('Open')),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Details')).dy, greaterThan(30));
    expect(tester.getCenter(find.text('Details')).dx, closeTo(200, 1));
    await tester.tapAt(const Offset(10, 280));
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsNothing);
  });

  testWidgets('a merge goes away without a trace', (WidgetTester tester) async {
    await show(tester, merge(<Widget>[box(40, 40), box(112, 40)]));
    await tester.pumpWidget(app(const SizedBox()));
    expect(tester.takeException(), isNull);
    expect(tester.allRenderObjects.whereType<RenderGlass>(), isEmpty);
  });
}
