import 'dart:math' as math;

import 'package:flutter/material.dart' hide Simulation;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design_example/gallery/apps/liquid/app.dart';
import 'package:liquid_glass_design_example/gallery/apps/liquid/scenes.dart';
import 'package:liquid_glass_design_example/gallery/apps/liquid/simulation.dart';

const Size room = Size(390, 700);

Simulation water(Scene scene, [Size size = room]) => Simulation(
  width: size.width,
  height: size.height,
  goals: layoutScene(scene, size).goals,
);

void run(Simulation sim, double seconds, [double hz = 60]) {
  for (int i = 0; i < (seconds * hz).round(); i++) {
    sim.advance(1 / hz);
  }
}

void finite(Simulation sim) {
  for (final Body b in sim.bodies) {
    for (final double v in <double>[
      b.x,
      b.y,
      b.width,
      b.height,
      b.vx,
      b.vy,
      b.reveal,
    ]) {
      expect(v.isFinite, isTrue, reason: 'body ${b.index}');
    }
  }
}

void main() {
  group('simulation', () {
    test('drops stay inside, whatever hits them', () {
      final Simulation sim = water(Scene.drops);
      final math.Random random = math.Random(3);
      for (int i = 0; i < 900; i++) {
        if (i % 45 == 0) {
          sim.ripple(
            random.nextDouble() * 390,
            random.nextDouble() * 700,
            strength: 1600,
          );
          sim
            ..gravityX = (random.nextDouble() - 0.5) * 1400
            ..gravityY = (random.nextDouble() - 0.5) * 1400;
        }
        sim.advance(1 / 60);
        for (final Body b in sim.bodies.where((Body b) => b.loose)) {
          expect(b.x - b.width / 2, greaterThan(-6));
          expect(b.x + b.width / 2, lessThan(396));
          expect(b.y - b.height / 2, greaterThan(-6));
          expect(b.y + b.height / 2, lessThan(706));
          expect(
            math.sqrt(b.vx * b.vx + b.vy * b.vy),
            lessThanOrEqualTo(maxSpeed + 1),
          );
        }
      }
    });

    test('the same at 60 and 120 Hz', () {
      final Simulation a = water(Scene.drops);
      final Simulation b = water(Scene.drops);
      for (final Simulation s in <Simulation>[a, b]) {
        s.ripple(195, 350);
      }
      run(a, 4, 60);
      run(b, 4, 120);
      for (int i = 0; i < pieceCount; i++) {
        expect((a.bodies[i].x - b.bodies[i].x).abs(), lessThan(1.5));
        expect((a.bodies[i].y - b.bodies[i].y).abs(), lessThan(1.5));
      }
    });

    test('a stretched drop keeps its area', () {
      final Simulation sim = water(Scene.drops)..ambient = false;
      run(sim, 3);
      final Body b = sim.bodies[1];
      final double area = b.width * b.height;
      sim
        ..hold(1, b.x, b.y)
        ..fling(1, 1300, 0);
      double longest = 0;
      for (int i = 0; i < 20; i++) {
        sim.advance(1 / 60);
        longest = math.max(longest, b.width / b.height);
        expect(b.width * b.height, closeTo(area, area * 0.05));
      }
      expect(longest, greaterThan(1.1));
    });

    test('without ambience it comes to rest and sleeps', () {
      final Simulation sim = water(Scene.home)..ambient = false;
      run(sim, 8);
      expect(sim.isAsleep, isTrue);
      final double t = sim.time;
      run(sim, 1);
      expect(sim.time, t);
      sim.ripple(195, 350);
      expect(sim.isAsleep, isFalse);
    });

    test('a long pause does not break it', () {
      final Simulation sim = water(Scene.drops);
      sim.ripple(100, 100, strength: 2000);
      sim.advance(5);
      sim.advance(5);
      run(sim, 1);
      finite(sim);
      expect(sim.time, lessThan(1.3));
    });

    test('a screen builds up and shows its content when it is there', () {
      final Simulation sim = water(Scene.drops);
      sim.aim(layoutScene(Scene.home, room).goals);
      sim.advance(0.1);
      expect(sim.bodies[1].reveal, lessThan(0.2));
      run(sim, 2.5);
      final Body card = sim.bodies[1];
      expect(card.content, Content.clock.index);
      expect(card.reveal, greaterThan(0.97));
      expect(card.width, closeTo(card.goal.width, 2));
    });

    test('a hard pull tears a drop off, which comes home', () {
      final Simulation sim = water(Scene.home);
      run(sim, 2);
      final Body card = sim.bodies[1];
      final double width = card.width;
      sim.pull(1, 300, 0);
      run(sim, 0.6);
      expect(card.width, greaterThan(width + 20));
      final int j = sim.bodies
          .firstWhere((Body b) => !b.loose && b.goal.content == 0)
          .index;
      sim
        ..tear(j, 360, 100)
        ..release(1);
      expect(sim.bodies[j].loose, isTrue);
      run(sim, 0.2);
      sim.sendHome(j);
      run(sim, 3);
      expect(sim.bodies[j].loose, isFalse);
      expect((sim.bodies[j].x - sim.bodies[j].goal.x).abs(), lessThan(8));
      expect(card.width, closeTo(width, 4));
    });

    test('a step costs little', () {
      final Simulation sim = water(Scene.drops);
      final Stopwatch watch = Stopwatch()..start();
      run(sim, 100, 120);
      final double ms = watch.elapsedMicroseconds / 1000 / 12000;
      // ignore: avoid_print
      print('one step: ${(ms * 1000).toStringAsFixed(1)} µs');
      expect(ms, lessThan(1));
    });
  });

  group('layout', () {
    for (final Size size in const <Size>[
      Size(360, 740),
      Size(390, 844),
      Size(1100, 760),
      Size(1600, 1000),
    ]) {
      test(
        'cards lie apart and inside at ${size.width.round()}x${size.height.round()}',
        () {
          for (final Scene scene in Scene.values) {
            final List<Goal> cards = layoutScene(
              scene,
              size,
            ).goals.where((Goal g) => g.content != 0).toList();
            for (int i = 0; i < cards.length; i++) {
              final Goal a = cards[i];
              final Rect r = Rect.fromCenter(
                center: Offset(a.x, a.y),
                width: a.width,
                height: a.height,
              );
              expect(
                (Offset.zero & size).contains(r.topLeft),
                isTrue,
                reason: '$scene $r',
              );
              expect(
                (Offset.zero & size).contains(r.bottomRight),
                isTrue,
                reason: '$scene $r',
              );
              for (final Goal b in cards.skip(i + 1)) {
                final Rect q = Rect.fromCenter(
                  center: Offset(b.x, b.y),
                  width: b.width,
                  height: b.height,
                );
                expect(
                  r.inflate(9).overlaps(q),
                  isFalse,
                  reason: '$scene $r $q',
                );
              }
            }
          }
        },
      );
    }
  });

  group('app', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await GlassShaderRegistry.load();
    });

    Future<void> pass(WidgetTester tester, [double seconds = 2.5]) async {
      for (int i = 0; i < (seconds * 20).round(); i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<LiquidAppState> open(
      WidgetTester tester, {
      Size size = const Size(390, 844),
      bool touring = false,
      bool calm = false,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(GlassShaderRegistry.load);
      final GlobalKey<LiquidAppState> app = GlobalKey<LiquidAppState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: calm),
              child: LiquidApp(key: app, touring: touring),
            ),
          ),
        ),
      );
      await pass(tester, 0.5);
      return app.currentState!;
    }

    Future<void> leave(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }

    Set<Object?> ids(WidgetTester tester) => <Object?>{
      for (final GlassSurface s in tester.widgetList<GlassSurface>(
        find.byType(GlassSurface),
      ))
        if (s.glassId != null) s.glassId,
    };

    for (final Size size in const <Size>[
      Size(360, 740),
      Size(390, 844),
      Size(1600, 1000),
    ]) {
      testWidgets(
        'every scene fits ${size.width.round()} and keeps its glass',
        (WidgetTester tester) async {
          final LiquidAppState app = await open(tester, size: size);
          final Set<Object?> at = ids(tester);
          expect(at, hasLength(pieceCount));
          for (final Scene s in <Scene>[
            Scene.home,
            Scene.player,
            Scene.controls,
            Scene.drops,
          ]) {
            await tester.tap(find.bySemanticsLabel(s.label));
            await pass(tester);
            expect(app.scene, s);
            expect(ids(tester), at);
            expect(tester.takeException(), isNull);
          }
          await leave(tester);
        },
      );
    }

    testWidgets('home grows into the player, the slider and the buttons work', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      final LiquidAppState app = await open(tester);
      app.go(Scene.home);
      await pass(tester);
      await tester.tap(find.bySemanticsLabel('Open the player'));
      await pass(tester);
      expect(app.scene, Scene.player);
      expect(find.text('Tidal Drift'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Pause'));
      await pass(tester, 0.5);
      expect(app.model.playing.value, isFalse);
      final double at = app.model.position.value;
      await tester.drag(
        find.bySemanticsLabel('Position'),
        const Offset(100, 0),
      );
      await pass(tester, 0.5);
      expect(app.model.position.value, greaterThan(at + 20));
      expect(app.scene, Scene.player);
      await tester.tap(find.bySemanticsLabel('Next title'));
      await pass(tester);
      expect(find.text('Glass Harbour'), findsOneWidget);
      await leave(tester);
      semantics.dispose();
    });

    testWidgets('toggles and the liquid levels work', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      final LiquidAppState app = await open(tester);
      app.go(Scene.controls);
      await pass(tester);
      await tester.tap(find.bySemanticsLabel('Focus'));
      await pass(tester);
      expect(app.model.lit.value, contains('Focus'));
      await tester.drag(find.bySemanticsLabel('Volume'), const Offset(0, -600));
      await pass(tester);
      expect(app.model.volume.value, 1);
      await tester.drag(
        find.bySemanticsLabel('Brightness'),
        const Offset(0, 600),
      );
      await pass(tester);
      expect(app.model.brightness.value, 0);
      expect(tester.takeException(), isNull);
      await leave(tester);
      semantics.dispose();
    });

    testWidgets('dragging a drop moves it, pulling a card tears a drop off', (
      WidgetTester tester,
    ) async {
      final LiquidAppState app = await open(tester);
      final Body drop = app.simulation!.bodies[4];
      final Offset from = Offset(drop.x, drop.y);
      final TestGesture finger = await tester.startGesture(from);
      for (int i = 1; i <= 10; i++) {
        await finger.moveTo(from + Offset(-10.0 * i, 0));
        await tester.pump(const Duration(milliseconds: 30));
      }
      await pass(tester, 0.5);
      expect(drop.x, closeTo(from.dx - 100, 25));
      await finger.up();

      app.go(Scene.home);
      await pass(tester);
      final Body card = app.simulation!.bodies[1];
      final Offset grab = Offset(card.x, card.y);
      final TestGesture pull = await tester.startGesture(grab);
      for (int i = 1; i <= 12; i++) {
        await pull.moveTo(grab + Offset(0, -26.0 * i));
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(app.simulation!.bodies.where((Body b) => b.loose), hasLength(1));
      await pull.up();
      await pass(tester);
      expect(app.simulation!.bodies.where((Body b) => b.loose), isEmpty);
      expect(tester.takeException(), isNull);
      await leave(tester);
    });

    testWidgets('the tour goes round until a touch', (
      WidgetTester tester,
    ) async {
      final LiquidAppState app = await open(tester, touring: true);
      await pass(tester, tourStay);
      expect(app.scene, Scene.home);
      await tester.tapAt(const Offset(200, 100));
      await pass(tester, tourStay + 1);
      expect(app.scene, Scene.home);
      expect(app.touring, isFalse);
      await tester.tap(find.text('Play tour'));
      await pass(tester, 1.6);
      expect(app.scene, Scene.player);
      await leave(tester);
    });

    testWidgets('it follows a new size, and a chosen look', (
      WidgetTester tester,
    ) async {
      final LiquidAppState app = await open(tester);
      app.go(Scene.home);
      await pass(tester);
      tester.view.physicalSize = const Size(1200, 760);
      await pass(tester);
      expect(tester.takeException(), isNull);
      expect(app.simulation!.bodies[1].goal.width, 420);
      await leave(tester);
    });

    testWidgets('number keys change the scene', (WidgetTester tester) async {
      final LiquidAppState app = await open(tester);
      await tester.tapAt(const Offset(10, 300));
      await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
      await pass(tester);
      expect(app.scene, Scene.controls);
      await leave(tester);
    });

    testWidgets('with reduced motion everything is there at once and rests', (
      WidgetTester tester,
    ) async {
      final LiquidAppState app = await open(tester, calm: true, touring: true);
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      final Body card = app.simulation!.bodies[1];
      expect(card.width, card.goal.width);
      expect(card.reveal, 1);
      expect(find.text('9:41'), findsOneWidget);
      expect(find.text('Play tour'), findsNothing);
      await leave(tester);
    });
  });
}
