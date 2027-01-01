import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design_example/gallery/app.dart';
import 'package:liquid_glass_design_example/gallery/apps/pictures.dart';
import 'package:liquid_glass_design_example/gallery/backgrounds/backgrounds.dart';
import 'package:liquid_glass_design_example/gallery/controls/code_block.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadCodeFont();
    await GlassShaderRegistry.load();
    await Wallpapers.load();
    await pumpEventQueue();
  });

  // The players and backgrounds never rest, so there is no settling.
  Future<void> pass(WidgetTester tester, [int times = 8]) async {
    for (int i = 0; i < times; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, String route, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(GalleryApp(key: UniqueKey(), initialRoute: route));
    await pass(tester);
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  const List<Size> sizes = <Size>[Size(390, 844), Size(1440, 900)];

  for (final Size size in sizes) {
    final String at = 'at ${size.width.round()}';
    final bool phone = size.width < 720;

    testWidgets('music: play, Now Playing, queue and back $at', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await open(tester, '/examples/music', size);
      expect(
        find.bySemanticsLabel('Back to the examples'),
        phone ? findsOneWidget : findsNothing,
      );
      await tester.tap(
        find.bySemanticsLabel(
          'Open Now Playing: Harbour Lights, Low Tide Society',
        ),
      );
      await pass(tester);
      expect(find.bySemanticsLabel('Position'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Play').first);
      await pass(tester, 12);
      expect(find.bySemanticsLabel('Pause'), findsWidgets);
      expect(find.text('0:49'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Show the queue'));
      await pass(tester);
      expect(find.text('Queue'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pass(tester);
      expect(find.text('Queue'), findsNothing);
      // Dragged down, Now Playing is the mini player again.
      await tester.drag(find.bySemanticsLabel('Volume'), const Offset(0, 500));
      await pass(tester);
      expect(find.bySemanticsLabel('Position'), findsNothing);
      expect(tester.takeException(), isNull);
      await leave(tester);
      semantics.dispose();
    });

    testWidgets(
      'control centre: toggle, pull, open a tile and split focus $at',
      (WidgetTester tester) async {
        final SemanticsHandle semantics = tester.ensureSemantics();
        await open(tester, '/examples/control-centre', size);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Torch')),
          isSemantics(isSelected: false),
        );
        await tester.tap(find.bySemanticsLabel('Torch'));
        await pass(tester);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Torch')),
          isSemantics(isSelected: true),
        );
        // Up past the end: full, and not more.
        await tester.drag(
          find.bySemanticsLabel('Volume'),
          const Offset(0, -500),
          warnIfMissed: false,
        );
        await pass(tester);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Volume')),
          isSemantics(value: '100 %'),
        );
        await tester.tap(find.bySemanticsLabel('Open connections'));
        await pass(tester, 12);
        expect(find.text('Flight mode'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await pass(tester, 12);
        expect(find.text('Flight mode'), findsNothing);
        await tester.tap(find.bySemanticsLabel('Focus: off'));
        await pass(tester);
        await tester.tap(find.bySemanticsLabel('Work focus'));
        await pass(tester);
        expect(find.bySemanticsLabel('Focus: Work'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await leave(tester);
        semantics.dispose();
      },
    );

    testWidgets('maps: zoom, search a place, go and close it $at', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await open(tester, '/examples/maps', size);
      await tester.tap(find.bySemanticsLabel('Zoom in'));
      await pass(tester);
      await tester.tap(find.byType(GlassSearchBar));
      await pass(tester);
      await tester.enterText(find.byType(EditableText), 'library');
      await pass(tester);
      await tester.tap(find.bySemanticsLabel('Lantern Library, Library'));
      await pass(tester, 12);
      expect(find.textContaining(' min · '), findsOneWidget);
      await tester.tap(find.text('Go'));
      await pass(tester, 12);
      expect(find.text('End'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pass(tester, 12);
      expect(find.textContaining(' min · '), findsNothing);
      expect(find.text('Nearby'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await leave(tester);
      semantics.dispose();
    });

    testWidgets('photos: open, swipe, pull down and select $at', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await open(tester, '/examples/photos', size);
      final Finder first = find.bySemanticsLabel(RegExp(r'^Open .* 1$'));
      await tester.tap(first);
      await pass(tester, 12);
      expect(find.text('Done'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await pass(tester, 12);
      final Finder second = find.bySemanticsLabel(RegExp(r' 2$'));
      expect(second, findsWidgets);
      // Pulled down, it goes back into its tile.
      await tester.drag(
        find.byWidgetPredicate(
          (Widget w) =>
              w is CustomPaint &&
              w.painter is PicturePainter &&
              (w.painter! as PicturePainter).index == 1,
        ),
        const Offset(0, 300),
      );
      await pass(tester, 12);
      expect(find.text('Done'), findsNothing);
      await tester.tap(find.text('Select'));
      await pass(tester);
      await tester.tap(find.bySemanticsLabel(RegExp(r'^Select .* 1$')));
      await pass(tester);
      expect(find.text('1 selected'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Remove the selected'));
      await pass(tester, 12);
      expect(find.bySemanticsLabel(RegExp(r'^Open .* 1$')), findsNothing);
      expect(tester.takeException(), isNull);
      await leave(tester);
      semantics.dispose();
    });
  }
}
