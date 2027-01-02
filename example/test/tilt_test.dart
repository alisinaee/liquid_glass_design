// Tilted cards stay clear of their neighbours, move without rebuilding and lie still for
// who asked for less motion.
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design/src/engine/glass_render.dart';
import 'package:liquid_glass_design_example/gallery/app.dart';
import 'package:liquid_glass_design_example/gallery/catalog/registry.dart';
import 'package:liquid_glass_design_example/gallery/catalog/specimen.dart';
import 'package:liquid_glass_design_example/gallery/playgrounds/tilt_neon.dart';

Widget _page(String slug, {bool calm = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(size: const Size(900, 900), disableAnimations: calm),
    child: Material(
      child: SingleChildScrollView(
        child: Specimens(
          spec: componentSpecs[slug]!,
          variants: componentSpecs[slug]!.variants,
          most: 2,
        ),
      ),
    ),
  ),
);

Future<TestGesture> _point(WidgetTester tester, Offset at) async {
  final TestGesture mouse = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
  );
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(at);
  for (int i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  return mouse;
}

// Whether the tilt page's specimen moves: frames keep coming only then.
Future<bool> _moves(WidgetTester tester) async {
  for (int i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  return tester.binding.hasScheduledFrame;
}

Widget _sways({bool calm = false, ScrollController? scroll}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(size: const Size(800, 600), disableAnimations: calm),
    child: Material(
      child: ListView(
        controller: scroll,
        children: <Widget>[
          SizedBox(
            height: 340,
            child: Builder(
              builder: (BuildContext context) => tiltSpec.build(
                context,
                tiltSpec.defaults,
                (String _, Object _) {},
              ),
            ),
          ),
          const SizedBox(height: 2000),
        ],
      ),
    ),
  ),
);

void main() {
  testWidgets('the tilt page sways until it is taken in hand', (
    WidgetTester tester,
  ) async {
    final ScrollController scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(_sways(scroll: scroll));
    expect(await _moves(tester), isTrue);

    final TestGesture mouse = await _point(tester, const Offset(400, 80));
    expect(await _moves(tester), isFalse);
    await mouse.moveTo(const Offset(5, 590));
    expect(await _moves(tester), isTrue);

    // Off the screen it asks for no frames.
    scroll.jumpTo(1200);
    expect(await _moves(tester), isFalse);
    scroll.jumpTo(0);
    expect(await _moves(tester), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the picture card of an app turns under the pointer', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GalleryApp(initialRoute: '/examples'));
    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final Finder card = find
        .byWidgetPredicate(
          (Widget w) => w is GlassSurface && w.tilt == GlassTilt.subtle,
        )
        .first;
    await tester.ensureVisible(card);
    await tester.pump(const Duration(milliseconds: 200));
    await _point(tester, tester.getBottomRight(card) - const Offset(8, 8));
    final RenderGlass glass = tester.allRenderObjects
        .whereType<RenderGlass>()
        .firstWhere((RenderGlass g) => g.body.turn.dx > 0.3);
    expect(glass.pose, isNotNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 12));
  });

  testWidgets('no sway for who asked for less motion', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_sways(calm: true));
    expect(await _moves(tester), isFalse);
  });

  for (final String slug in <String>['card', 'button']) {
    testWidgets('$slug: a tilted specimen stays clear of its neighbours', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_page(slug));
      final Finder glass = find.byType(GlassSurface);
      final List<Rect> flat = <Rect>[
        for (int i = 0; i < glass.evaluate().length; i++)
          tester.getRect(glass.at(i)),
      ];
      // Towards a corner, where it leans furthest.
      final TestGesture mouse = await _point(
        tester,
        flat.first.bottomRight - const Offset(3, 3),
      );

      // Nothing is rebuilt while the pointer moves over it.
      final List<Widget> built = <Widget>[];
      debugOnRebuildDirtyWidget = (Element e, bool _) => built.add(e.widget);
      addTearDown(() => debugOnRebuildDirtyWidget = null);
      for (int i = 0; i < 10; i++) {
        await mouse.moveBy(const Offset(-2, -1));
        await tester.pump(const Duration(milliseconds: 16));
      }
      debugOnRebuildDirtyWidget = null;
      expect(built, isEmpty);

      // It grows by its lift and no more, far less than the room to the next one.
      final Rect raised = flat.first.inflate(flat.first.longestSide * 0.06);
      for (final Rect other in flat.skip(1)) {
        expect(raised.overlaps(other), isFalse, reason: '$raised $other');
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('$slug: no tilt for who asked for less motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_page(slug, calm: true));
      expect(
        tester
            .widgetList<GlassSurface>(find.byType(GlassSurface))
            .where((GlassSurface s) => s.tilt != null),
        isEmpty,
      );
    });
  }
}
