import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_example/site/content.dart';
import 'package:liquid_glass_design_example/site/icons.dart';
import 'package:liquid_glass_design_example/site/site_controller.dart';
import 'package:liquid_glass_design_example/site/site_shell.dart';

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
}
