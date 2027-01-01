import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_example/lanes/lanes_view.dart';
import 'package:liquid_glass_design_example/lanes/scenes.dart';
import 'package:liquid_glass_design_example/lanes/spring.dart';

final content =
    jsonDecode(File('assets/content.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final f in ['BigShoulders', 'MonaSansWide', 'MonaSans']) {
      final bytes = File('assets/fonts/$f.ttf').readAsBytesSync();
      await (FontLoader(
        f,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  // Values from spring.ts: value and velocity after every tenth step of 1/60.
  test('spring moves as in the TypeScript', () {
    final expected = {
      (1.2, 0.86): [
        0.38593806351480464, 2.9994551825860647, 0.7811847912128835, //
        1.6313493913474775, 0.951706947491257, 0.5418382563960746,
      ],
      (1.0, 1.0): [
        0.2815978300779747, 2.3089597822383157, 0.6189416091789546, //
        1.6205194431315515, 0.8210255535859308, 0.8530085557688859,
      ],
    };
    expected.forEach((kind, values) {
      final spring = Spring(0, kind.$1, kind.$2)..target = 1;
      final got = <double>[];
      for (var k = 0; k < 30; k++) {
        spring.step(1 / 60);
        if (k % 10 == 9) got.addAll([spring.value, spring.velocity]);
      }
      for (var i = 0; i < values.length; i++) {
        expect(got[i], closeTo(values[i], 1e-9));
      }
    });
  });

  // Texts from scenes.ts, run with node on the same content.
  test('scenes pick the same texts as scenes.ts', () {
    final s = buildScenes(content);
    List<String> t(LaneScene scene, int i) => [
      for (final x in scene.text(i)) x.text,
    ];
    const packages = [
      'LogSpy',
      'flutter_atlas',
      'pubpilot',
      'back_button_handler',
    ];
    const notes = [
      'Ali Sinaee',
      'alisinaiasl@gmail.com',
      '+98 916 236 3723',
      'Tehran, Iran',
    ];
    expect(t(s.home, -34), packages);
    expect(t(s.home, 2), packages);
    expect(t(s.home, -4), ['Senior Flutter Developer', 'AI-Agent Engineer']);
    expect(t(s.home, 1), notes);
    expect(t(s.home, 13), notes);
    expect(t(s.home, 0), [
      'ToBank SDUI',
      'AppStudio Runtime',
      'ToBank',
      'Home Palette',
    ]);
    expect(t(s.home, 34), ['Flutter', 'Dart', 'iOS', 'Android']);
    expect(t(s.menu, -4), ['About']);
    expect(t(s.menu, 0), ['Work']);
    expect(t(s.section[SceneId.experience]!, 0), [
      'ToBank SDUI',
      'Codex Account Manager',
      'AppStudio Runtime',
      'Lightning',
    ]);
    expect(t(s.section[SceneId.experience]!, 34), [
      'Dusk VPN',
      'Rashnu',
      'Dolphin Tracker',
      'Hamkelasi',
    ]);
    expect(t(s.section[SceneId.skills]!, -34), [
      'MCP servers',
      'AI agents',
      'Swift and SwiftUI',
      'Claude Code',
    ]);
    expect(s.links.length, 258);
    expect(s.links['Dolphin Tracker'], '/experience/dolphin-tracker');
    expect(s.links['Desktop apps'], '/skills/mobile');
    expect(s.links['riverpod'], '/skills/state-management');
  });

  for (final size in const [Size(1440, 900), Size(390, 844), Size(844, 390)]) {
    final name = '${size.width.toInt()}x${size.height.toInt()}';

    Future<LanesController> open(WidgetTester tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final lanes = LanesController(content: content)..calm = true;
      addTearDown(lanes.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: LanesView(controller: lanes),
        ),
      );
      await tester.pump(const Duration(milliseconds: 40));
      return lanes;
    }

    testWidgets('rows cover the whole screen at $name', (tester) async {
      final field = (await open(tester)).field;
      final c = math.cos(field.angle), s = math.sin(field.angle);
      for (var x = 0.0; x <= size.width; x += size.width / 20) {
        for (var y = 0.0; y <= size.height; y += size.height / 60) {
          final v = -(x - size.width / 2) * s + (y - size.height / 2) * c;
          expect(
            field.lanes.any(
              (l) => l.visible && (v - l.v).abs() <= l.h / 2 + 1e-6,
            ),
            isTrue,
            reason: 'gap at $x,$y',
          );
        }
      }
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('menu titles are whole at $name', (tester) async {
      final lanes = await open(tester);
      lanes.show(SceneId.menu);
      for (var i = 0; i < 180; i++) {
        await tester.pump(const Duration(milliseconds: 33));
      }
      final titles = lanes.menuTitles;
      expect(titles.map((t) => t.label), [
        'About',
        'Skills',
        'Work',
        'Packages',
        'Contact',
      ]);
      for (final t in titles) {
        final c = math.cos(t.angle), s = math.sin(t.angle);
        for (final dx in [-0.5, 0.5]) {
          for (final dy in [-0.4, 0.4]) {
            final w = t.size.width * dx, h = t.size.height * dy;
            final p = t.center + Offset(w * c - h * s, w * s + h * c);
            expect(
              (Offset.zero & size).inflate(0.5).contains(p),
              isTrue,
              reason: '${t.label} at $p',
            );
          }
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
