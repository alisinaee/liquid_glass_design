import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_example/site/about.dart';
import 'package:liquid_glass_design_example/site/content.dart';
import 'package:liquid_glass_design_example/site/dock.dart';
import 'package:liquid_glass_design_example/site/icons.dart';
import 'package:liquid_glass_design_example/site/look.dart';
import 'package:liquid_glass_design_example/site/menu_layer.dart';
import 'package:liquid_glass_design_example/site/parts.dart';
import 'package:liquid_glass_design_example/site/paper_parts.dart';
import 'package:liquid_glass_design_example/site/section.dart';
import 'package:liquid_glass_design_example/site/site_controller.dart';
import 'package:liquid_glass_design_example/site/site_shell.dart';
import 'package:liquid_glass_design_example/site/widgets.dart';

void main() {
  late SiteContent content;

  setUpAll(() async {
    content = SiteContent.parse(File('assets/content.json').readAsStringSync());
    for (final f in {
      'Geist': 'Geist',
      'GoogleSans': 'GoogleSans',
      'SNPro': 'SNPro',
      'MonaSans': 'MonaSans',
    }.entries) {
      final bytes = File('assets/fonts/${f.value}.ttf').readAsBytesSync();
      await (FontLoader(
        f.key,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  Future<void> show(
    WidgetTester tester,
    SiteController c,
    Size size, {
    double text = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: SiteShell(
            controller: c,
            content: content,
            background: const ColoredBox(color: Colors.black),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('every icon and mark parses', () {
    for (final svg in [...kIcons.values, ...kLogos.values.map((l) => l.$2)]) {
      for (final m in RegExp(r' d="([^"]*)"').allMatches(svg)) {
        expect(() => parsePath(m[1]!), returnsNormally, reason: m[1]);
      }
    }
  });

  const sizes = [
    Size(1440, 900),
    Size(1024, 768),
    Size(390, 844),
    Size(844, 390),
    Size(320, 640),
  ];
  final scenes = SiteScene.values.where((s) => s != SiteScene.menu).toList();

  for (final size in sizes) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('every scene fits $size at $scale', (tester) async {
        for (final scene in scenes) {
          final c = SiteController(initial: SiteRoute(scene));
          await show(tester, c, size, text: scale);
          expect(tester.takeException(), isNull, reason: '$scene');
          if (scene.isList) {
            final item = switch (scene) {
              SiteScene.skills => content.skillKeys.first,
              SiteScene.packages => content.packageKeys.first,
              _ => content.workKeys.last,
            };
            c.select(item, wide: size.width >= 820);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '$scene/$item');
          }
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  }

  test('addresses are read and written', () {
    for (final a in [
      '/',
      '/about',
      '/skills/mobile',
      '/experience/tobank-sdui',
      '/packages/logspy',
      '/contact',
      '/simple',
      '/experience?with=bloc',
    ]) {
      expect(SiteRoute.parse(Uri.parse(a)).uri.toString(), a);
    }
    final c = SiteController();
    c.open(SiteScene.skills);
    c.select('mobile', wide: false);
    expect(c.route.uri.path, '/skills/mobile');
    c.restore(Uri.parse('/skills'));
    expect(c.item, isNull);
    c.restore(Uri.parse('/'));
    expect(c.scene, SiteScene.home);
  });

  testWidgets('keyboard: Escape, arrows and focus', (tester) async {
    final c = SiteController(initial: const SiteRoute(SiteScene.skills));
    await show(tester, c, const Size(1440, 900));
    await tester.tap(find.text(content.skills.first.name).first);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(c.scene, SiteScene.home);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the lines of a service wrap prettily', (tester) async {
    final c = SiteController(initial: const SiteRoute(SiteScene.about));
    await show(tester, c, const Size(1440, 900));
    final text = content.about.parts.first.items.first.text;
    expect(
      find.byWidgetPredicate((w) => w is Pretty && w.parts.first.$1 == text),
      findsOneWidget,
    );
  });

  testWidgets('choosing a row or a filter changes what is shown', (
    tester,
  ) async {
    final c = SiteController(initial: const SiteRoute(SiteScene.experience));
    await show(tester, c, const Size(1440, 900));
    final second = content.work[1].name;
    // Only its row names it, until it is chosen.
    expect(find.text(second), findsOneWidget);
    await tester.tap(find.text(second));
    await tester.pumpAndSettle();
    expect(find.text(second), findsNWidgets(2));

    expect(find.text(content.projects.first.name), findsWidgets);
    await tester.tap(find.text('Experience'));
    await tester.pumpAndSettle();
    expect(find.text(content.projects.first.name), findsNothing);
  });

  testWidgets('arrows go on from a clicked row', (tester) async {
    final c = SiteController(initial: const SiteRoute(SiteScene.experience));
    await show(tester, c, const Size(1440, 900));
    await tester.tap(find.text(content.work[1].name));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(c.item, content.workKeys[2]);
  });

  testWidgets('copy says Copied for a moment', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    final c = SiteController(initial: const SiteRoute(SiteScene.contact));
    await show(tester, c, const Size(1440, 900));
    await tester.tap(find.text('Copy email'));
    await tester.pump();
    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text('Copy email'), findsOneWidget);
  });

  testWidgets('a hovered pill turns black on white, icon too', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    final c = SiteController();
    await show(tester, c, const Size(1440, 900));
    final pill = find.ancestor(
      of: find.text('GitHub'),
      matching: find.byType(Pill),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(pill));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 80));

    Color ink(Finder of) =>
        DefaultTextStyle.of(tester.element(of)).style.color!;
    final text = find.text('GitHub');
    expect(
      ink(text).computeLuminance(),
      inExclusiveRange(0, 1),
      reason: 'eased',
    );
    await tester.pumpAndSettle();
    expect(ink(text), kBlack);
    expect(
      ink(find.descendant(of: pill, matching: find.byType(SiteLogo))),
      kBlack,
    );

    // The white lies below the text and the mark, not over them.
    final box = tester.widget<Container>(
      find.descendant(of: pill, matching: find.byType(Container)).first,
    );
    expect((box.decoration! as BoxDecoration).color, kWhite);
    expect((box.foregroundDecoration! as BoxDecoration).color, isNull);
  });

  testWidgets('a box that leaves is still there for a moment', (tester) async {
    final c = SiteController();
    await show(tester, c, const Size(1440, 900));
    double seen() => tester
        .widget<Opacity>(
          find
              .descendant(
                of: find.byType(BoxArrival),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    final before = tester.state(find.byType(BoxArrival));
    c.toggleMenu();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // The same box, which does not start to come in again.
    expect(tester.state(find.byType(BoxArrival)), same(before));
    expect(seen(), greaterThan(.9));
    await tester.pumpAndSettle();
    expect(find.byType(BoxArrival), findsNothing);
  });

  for (final calm in [false, true]) {
    testWidgets('a box is gone after 0.34 s, reduced motion $calm', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: calm);
      final c = SiteController();
      await show(tester, c, const Size(1440, 900));
      c.toggleMenu();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      expect(find.byType(BoxArrival), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.pump();
      expect(find.byType(BoxArrival), findsNothing);
    });
  }

  testWidgets('a hovered globe darkens on the white pill', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    final c = SiteController(initial: const SiteRoute(SiteScene.experience));
    await show(tester, c, const Size(1440, 900));
    // The first entry that has a plain link.
    final globe = find.byWidgetPredicate(
      (w) => w is SiteIcon && w.name == 'globe',
    );
    for (final key in content.workKeys) {
      c.select(key, wide: true);
      await tester.pumpAndSettle();
      if (globe.evaluate().isNotEmpty) break;
    }
    Color? ink() => tester.widget<SiteIcon>(globe.first).color;
    expect(ink(), Tone.teal.line);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await tester.ensureVisible(globe.first);
    await tester.pumpAndSettle();
    await mouse.moveTo(tester.getCenter(globe.first));
    await tester.pump();
    expect(ink(), Tone.teal.dark);
  });

  testWidgets('the simple page rises when it is there', (tester) async {
    final c = SiteController();
    await show(tester, c, const Size(1440, 900));
    c.toggleSimple();
    await tester.pump();
    double first() => tester
        .widget<Opacity>(
          find
              .descendant(of: find.byType(Rise), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    await tester.pump(const Duration(milliseconds: 300));
    expect(first(), 0);
    await tester.pump(const Duration(milliseconds: 200));
    expect(first(), greaterThan(0));
    await tester.pumpAndSettle();
    expect(first(), 1);
  });

  testWidgets('a finger that slides over the menu opens where it leaves', (
    tester,
  ) async {
    final c = SiteController()..toggleMenu();
    final pointed = <int?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: MenuLayer(
          controller: c,
          content: content,
          onPoint: pointed.add,
          titles: () => const [],
          laneAt: (at) => at.dy < 300 ? 0 : 2,
        ),
      ),
    );
    final finger = await tester.startGesture(const Offset(200, 100));
    await finger.moveTo(const Offset(200, 500));
    await finger.up();
    await tester.pump();
    expect(pointed, containsAllInOrder([0, 2, null]));
    expect(c.scene, SiteScene.sections[2]);
  });

  testWidgets('Space flips the Simple switch', (tester) async {
    final c = SiteController();
    await show(tester, c, const Size(1440, 900));
    final knob = tester.element(
      find
          .descendant(of: find.byType(Dock), matching: find.text('Simple'))
          .first,
    );
    Focus.of(knob).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(c.scene, SiteScene.simple);
  });

  testWidgets('the text of a filter turns as slowly as its ground', (
    tester,
  ) async {
    final c = SiteController(initial: const SiteRoute(SiteScene.experience));
    await show(tester, c, const Size(1440, 900));
    final word = find.descendant(
      of: find.byType(FilterPill),
      matching: find.text('Experience'),
    );
    await tester.tap(word);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(
      tester.widget<Text>(word).style!.color!.computeLuminance(),
      inExclusiveRange(0, 1),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(word).style!.color, kBlack);
  });
}
