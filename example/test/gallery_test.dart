import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_example/gallery/app.dart';
import 'package:liquid_glass_design_example/gallery/catalog.dart';
import 'package:liquid_glass_design_example/gallery/entry.dart';
import 'package:liquid_glass_design_example/gallery/pages/component.dart';

void main() {
  // A font that arrives while a test ends leaves a frame callback behind.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadCodeFont();
    await pumpEventQueue();
  });

  Future<void> open(
    WidgetTester tester,
    String route,
    Size size, [
    Brightness brightness = Brightness.dark,
  ]) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(GalleryApp(key: UniqueKey(), initialRoute: route));
    // Some demos never rest, so there is no settling.
    await tester.pump(const Duration(milliseconds: 400));
  }

  test('every address is used once', () {
    final Set<String> slugs = <String>{for (final Entry e in catalog) e.slug};
    expect(slugs.length, catalog.length);
    expect(slugs.contains('hero'), isFalse);
  });

  for (final Brightness brightness in Brightness.values) {
    testWidgets('every component page fits 320 px in ${brightness.name}', (
      WidgetTester tester,
    ) async {
      for (final Entry e in catalog) {
        await open(tester, '/${e.slug}', const Size(320, 640), brightness);
        expect(tester.takeException(), isNull, reason: e.slug);
        expect(find.text(e.summary), findsOneWidget, reason: e.slug);
      }
    });

    testWidgets('every bare picture fits in ${brightness.name}', (
      WidgetTester tester,
    ) async {
      for (final String slug in <String>[
        for (final Entry e in catalog) e.slug,
        'hero',
      ]) {
        await open(
          tester,
          '/shot/$slug?theme=${brightness.name}',
          const Size(480, 320),
        );
        expect(tester.takeException(), isNull, reason: slug);
        expect(find.byTooltip('Source on GitHub'), findsNothing);
      }
    });
  }

  testWidgets('the start page opens a component and comes back', (
    WidgetTester tester,
  ) async {
    await open(tester, '/', const Size(1200, 900));
    expect(find.text('Liquid Glass Design'), findsOneWidget);
    await tester.tap(find.text('GlassOpticalSpec'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('States'), findsNothing);
    expect(find.text('Code'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('All components'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Code'), findsNothing);
  });

  testWidgets('the tab bar goes to a category', (WidgetTester tester) async {
    await open(tester, '/', const Size(390, 800));
    await tester.tap(find.text('Input'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Input and content'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Input and content')).dy, lessThan(500));
  });
}
