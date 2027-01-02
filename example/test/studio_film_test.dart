import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design_example/gallery/apps/studio/app.dart';
import 'package:liquid_glass_design_example/gallery/apps/studio/film.dart';
import 'package:liquid_glass_design_example/gallery/apps/studio/look.dart';
import 'package:liquid_glass_design_example/gallery/apps/studio/rig.dart';

// Everything of a frame as numbers, with how far each may move in a sixtieth.
Iterable<(String, double, double)> values(FilmFrame f) sync* {
  for (final (int i, Pose p) in f.pieces.indexed) {
    yield ('x$i', p.x, 26);
    yield ('y$i', p.y, 26);
    yield ('w$i', p.w, 26);
    yield ('h$i', p.h, 26);
    yield ('n$i', p.n, 0.4);
    yield ('content$i', f.content[i], 0.15);
  }
  for (int l = 0; l < 3; l++) {
    yield ('angle$l', f.lampAngle[l], 3);
    yield ('power$l', f.lampPower[l], 0.1);
    yield ('neon$l', f.neon[l], 0.1);
  }
  yield ('day', f.day, 0.05);
  yield ('art', f.art, 0.05);
  yield ('focus', f.focus, 2);
  yield ('softX', f.softX, 8);
  yield ('soft', f.soft, 0.05);
  yield ('floor', f.floor, 0.05);
  yield ('strips', f.strips, 0.05);
  // The rings start with the blow.
  yield ('ripple', f.ripple, 0.2);
  yield ('edge', f.edge, 0.05);
  yield ('zoom', f.zoom, 0.01);
  yield ('panX', f.pan.dx, 2);
  yield ('panY', f.pan.dy, 2);
  yield ('letterbox', f.letterbox, 0.05);
  yield ('spacing', f.spacing, 1);
  yield ('iris', f.iris, 0.05);
  yield ('kelvin', f.kelvin, 60);
  yield ('fill', f.fill, 0.08);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await GlassShaderRegistry.load();
    await StudioAssets.load();
    await pumpEventQueue();
  });

  group('the film', () {
    for (final bool wide in <bool>[false, true]) {
      final String on = wide ? 'wide' : 'tall';

      test('is the same for the same second, $on', () {
        for (double t = 0; t < filmLength; t += 0.73) {
          final List<(String, double, double)> a = values(
            filmAt(t, wide: wide),
          ).toList();
          filmAt((t * 7) % filmLength, wide: wide);
          expect(values(filmAt(t, wide: wide)).toList(), a, reason: 'at $t');
          final List<(String, double, double)> again = values(
            filmAt(t + filmLength, wide: wide),
          ).toList();
          for (int i = 0; i < a.length; i++) {
            expect(again[i].$2, closeTo(a[i].$2, 1e-6), reason: a[i].$1);
          }
        }
      });

      test('never jumps, not between chapters and not as it loops, $on', () {
        const int steps = 45 * 60;
        List<(String, double, double)> last = values(
          filmAt(filmLength - 1 / 60, wide: wide),
        ).toList();
        for (int k = 0; k <= steps; k++) {
          final double t = k / 60;
          final List<(String, double, double)> now = values(
            filmAt(t, wide: wide),
          ).toList();
          for (int i = 0; i < now.length; i++) {
            expect(
              (now[i].$2 - last[i].$2).abs(),
              lessThanOrEqualTo(now[i].$3),
              reason: '${now[i].$1} at $t',
            );
          }
          last = now;
        }
      });
    }

    test('has no more pieces than one merge draws', () {
      expect(pieceCount, lessThanOrEqualTo(12));
      for (double t = 0; t < filmLength; t += 0.5) {
        expect(filmAt(t, wide: false).pieces, hasLength(pieceCount));
      }
    });

    test('tells its chapters in order, and stands still inside each', () {
      for (int i = 0; i < chapters.length; i++) {
        expect(chapterAt(chapters[i].start), i);
        expect(chapterAt(chapters[i].still), i);
        expect(
          filmAt(chapters[i].still, wide: false).caption,
          greaterThan(0.9),
        );
      }
    });
  });

  group('the light on the edges', () {
    test('lies on the outline, facing out', () {
      for (final Shape shape in const <Shape>[
        Shape(Rect.fromLTWH(20, 30, 300, 160), 38, 4.5),
        Shape(Rect.fromLTWH(0, 0, 120, 120), 999, 2),
        Shape(Rect.fromLTWH(5, 5, 260, 64), 999, 2),
      ]) {
        final List<EdgePoint> edge = outlineOf(shape);
        expect(edge.length, greaterThan(20));
        for (int i = 0; i < edge.length; i++) {
          final EdgePoint p = edge[i];
          expect(distanceTo(shape, p.at).abs(), lessThan(0.6));
          expect(p.normal.distance, closeTo(1, 1e-3));
          expect(distanceTo(shape, p.at + p.normal * 3), greaterThan(1));
          // No gap in it.
          expect(
            (edge[(i + 1) % edge.length].at - p.at).distance,
            lessThan(12),
          );
        }
      }
    });

    test('never crosses the inside of merged glass', () {
      for (final bool wide in <bool>[false, true]) {
        for (double t = 0; t < filmLength; t += 0.31) {
          final FilmFrame f = filmAt(t, wide: wide);
          final List<Shape> shapes = <Shape>[
            for (final Pose p in f.pieces)
              Shape(
                Rect.fromCenter(
                  center: Offset(p.x, p.y),
                  width: p.w,
                  height: p.h,
                ),
                p.radius,
                p.n,
              ),
          ];
          for (int i = 0; i < shapes.length; i++) {
            for (final EdgePoint p in outlineOf(shapes[i])) {
              if (freeEdge(shapes, i, p.at, f.spacing) <= 0) continue;
              for (int j = 0; j < shapes.length; j++) {
                if (j == i || shapes[j].rect == shapes[i].rect) continue;
                expect(
                  distanceTo(shapes[j], p.at),
                  greaterThan(0),
                  reason: 'piece $i over $j at $t',
                );
              }
            }
          }
        }
      }
    });
  });

  group('the studio', () {
    Future<void> pass(WidgetTester tester, [int times = 10]) async {
      for (int i = 0; i < times; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<StudioAppState> open(
      WidgetTester tester, {
      Size size = const Size(390, 844),
      bool calm = false,
      bool playing = true,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: size, disableAnimations: calm),
            child: Material(child: StudioApp(playing: playing)),
          ),
        ),
      );
      await pass(tester, 2);
      return tester.state(find.byType(StudioApp));
    }

    Future<void> leave(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    }

    for (final Size size in const <Size>[
      Size(360, 740),
      Size(1100, 700),
      Size(1600, 1000),
    ]) {
      testWidgets('lays out every chapter at ${size.width.round()}', (
        WidgetTester tester,
      ) async {
        final StudioAppState app = await open(
          tester,
          size: size,
          playing: false,
        );
        for (final Chapter c in chapters) {
          app.seek(c.still);
          await pass(tester, 3);
          expect(tester.takeException(), isNull, reason: c.name);
          expect(find.text(c.caption), findsOneWidget);
          for (final Shape s in app.shown.shapes) {
            expect(
              (Offset.zero & size).contains(s.rect.center),
              isTrue,
              reason: c.name,
            );
          }
        }
        expect(
          find.descendant(
            of: find.byType(GlassMerge),
            matching: find.byType(GlassSurface),
          ),
          findsNWidgets(pieceCount),
        );
        await leave(tester);
      });
    }

    testWidgets('plays, pauses, is scrubbed and answers the keys', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      final StudioAppState app = await open(tester);
      final double start = app.time;
      await pass(tester);
      expect(app.time, greaterThan(start + 0.4));
      await tester.tap(find.bySemanticsLabel('Pause'));
      await pass(tester, 3);
      final double held = app.time;
      await pass(tester);
      expect(app.time, held);
      expect(find.bySemanticsLabel('Play'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Film position'));
      await pass(tester, 3);
      expect(app.time, closeTo(filmLength / 2, 1.5));
      expect(app.taken, isFalse);
      await tester.drag(
        find.bySemanticsLabel('Film position'),
        const Offset(400, 0),
      );
      await pass(tester, 3);
      expect(app.time, greaterThan(40));

      app.seek(0);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await pass(tester, 2);
      expect(chapterAt(app.time), 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await pass(tester, 2);
      expect(chapterAt(app.time), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await pass(tester, 2);
      expect(app.playing.value, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await pass(tester, 2);
      expect(app.playing.value, isFalse);
      expect(tester.takeException(), isNull);
      await leave(tester);
      semantics.dispose();
    });

    testWidgets('hides its controls from a resting pointer', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      final StudioAppState app = await open(tester);
      GlassSurface bar() => tester.widget<GlassSurface>(
        find
            .ancestor(
              of: find.bySemanticsLabel('Film position'),
              matching: find.byType(GlassSurface),
            )
            .first,
      );
      expect(bar().presence, 1);
      await pass(tester, 80);
      expect(bar().presence, 0);
      // Any touch brings them back, and the studio is the viewer's.
      await tester.tapAt(const Offset(30, 300));
      await pass(tester, 12);
      expect(bar().presence, 1);
      expect(app.taken, isTrue);
      expect(app.playing.value, isFalse);
      expect(find.text('Drag a lamp. Throw the glass.'), findsOneWidget);
      await leave(tester);
      semantics.dispose();
    });

    testWidgets('changes the set by light', (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      final StudioAppState app = await open(tester);
      await tester.tap(find.bySemanticsLabel('Set: Gallery'));
      await pass(tester, 2);
      expect(app.taken, isTrue);
      expect(app.shown.day, inExclusiveRange(0, 1));
      await pass(tester, 40);
      expect(app.shown.day, closeTo(1, 0.02));
      await tester.tap(find.bySemanticsLabel('Set: Neon'));
      await pass(tester, 50);
      expect(app.shown.day, closeTo(0, 0.02));
      expect(app.shown.neon.first, closeTo(1, 0.02));
      await tester.tap(find.bySemanticsLabel('Play'));
      await pass(tester, 30);
      expect(app.taken, isFalse);
      expect(app.chosenSet.value, StudioSet.noir);
      await leave(tester);
      semantics.dispose();
    });

    testWidgets('lets a lamp be dragged along its rail and glass be thrown', (
      WidgetTester tester,
    ) async {
      final StudioAppState app = await open(tester, playing: false);
      app.seek(27);
      await pass(tester);
      final Offset lamp = app.shown.lampAt(1);
      final Offset to = app.shown.stage.toScreen(app.shown.stage.lamp(-90));
      final TestGesture finger = await tester.startGesture(lamp);
      await finger.moveTo(Offset.lerp(lamp, to, 0.5)!);
      await finger.moveTo(to);
      await finger.up();
      await pass(tester, 30);
      expect(app.taken, isTrue);
      // Turned a little further by the finger's lean.
      expect(
        ((app.shown.lampAngle[1] + 90 + 540) % 360 - 180).abs(),
        lessThan(32),
      );

      final Offset card = app.shown.shapes[0].rect.center;
      await tester.flingFrom(card, const Offset(0, 90), 900);
      await tester.pump(const Duration(milliseconds: 100));
      final double moved = app.offsets[0].dy;
      expect(moved, greaterThan(60));
      await pass(tester, 20);
      expect(app.offsets[0].dy, greaterThan(moved));
      // With the film it finds its place again.
      app.toggle();
      await pass(tester, 30);
      expect(app.offsets[0].distance, lessThan(2));
      await leave(tester);
    });

    testWidgets('has parts that work, and a piece stays put under them', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      final StudioAppState app = await open(tester, playing: false);
      app.seek(chapters.last.still);
      await pass(tester);
      app.take();
      await pass(tester, 20);

      for (final String label in const <String>[
        'Fill lamp',
        'Iris',
        'Key light colour temperature',
        'Play the light sequence',
        'Light sequence position',
        'Lamps orbit',
        'Lamps sweep',
        'Lamps stay still',
        'Key lamp follows the pointer',
      ]) {
        final Size size = tester
            .getSemantics(find.bySemanticsLabel(label))
            .rect
            .size;
        expect(size.shortestSide, greaterThanOrEqualTo(43), reason: label);
      }

      Future<void> tap(String label) async {
        await tester.tap(find.bySemanticsLabel(label));
        await pass(tester, 12);
      }

      final double fill = app.shown.lampPower[1];
      await tap('Fill lamp');
      expect(app.rig.fill, isFalse);
      expect(app.shown.lampPower[1], lessThan(fill * 0.2));
      await tap('Fill lamp');
      expect(app.rig.fill, isTrue);

      final List<Offset> before = <Offset>[
        for (final Shape s in app.shown.shapes) s.rect.center,
      ];
      void stayed() {
        for (int i = 0; i < before.length; i++) {
          expect(
            (app.shown.shapes[i].rect.center - before[i]).distance,
            lessThan(3),
            reason: 'piece $i',
          );
        }
      }

      // Round the dial, over its top, clockwise.
      final Offset dial = tester.getCenter(find.bySemanticsLabel('Iris'));
      final double r =
          tester.getRect(find.bySemanticsLabel('Iris')).width * 0.4;
      final double soft = app.shown.focus, bright = app.shown.exposure;
      final TestGesture turn = await tester.startGesture(dial + Offset(-r, 0));
      for (final Offset to in <Offset>[
        Offset(-r * 0.7, -r * 0.7),
        Offset(0, -r),
        Offset(r * 0.7, -r * 0.7),
      ]) {
        await turn.moveTo(dial + to);
        await tester.pump(const Duration(milliseconds: 40));
      }
      await turn.up();
      await pass(tester, 10);
      expect(app.rig.iris, greaterThan(0.7));
      expect(app.shown.exposure, lessThan(bright));
      expect(app.shown.focus, lessThan(soft));
      stayed();

      final Finder bars = find.bySemanticsLabel('Key light colour temperature');
      await tester.dragFrom(
        tester.getCenter(bars),
        Offset(-tester.getSize(bars).width, 0),
      );
      await pass(tester, 10);
      expect(app.rig.kelvin, warmest);
      expect(find.text('3200 K'), findsOneWidget);
      stayed();

      await tap('Play the light sequence');
      expect(app.rig.playing, isTrue);
      expect(app.rig.sequence, greaterThan(0));
      await tap('Pause the light sequence');
      final double at = app.rig.sequence;
      await pass(tester, 10);
      expect(app.rig.sequence, at);

      await tap('Lamps orbit');
      final double angle = app.shown.lampAngle[0];
      await pass(tester, 20);
      expect((app.shown.lampAngle[0] - angle).abs(), greaterThan(10));
      await tap('Lamps stay still');
      await pass(tester, 20);
      final double held = app.shown.lampAngle[0];
      await pass(tester, 20);
      expect(app.shown.lampAngle[0], closeTo(held, 1));

      // Keys on a focused control.
      await tester.tapAt(dial);
      final double iris = app.rig.iris;
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await pass(tester, 3);
      expect(app.rig.iris, closeTo(iris - 0.08, 0.001));
      semantics.dispose();
      await leave(tester);
    });

    testWidgets('stands still with reduced motion, chapter by chapter', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      final StudioAppState app = await open(tester, calm: true);
      expect(app.time, chapters.first.still);
      expect(find.bySemanticsLabel('Play'), findsNothing);
      for (int i = 1; i < chapters.length; i++) {
        await tester.tap(find.bySemanticsLabel('Next chapter'));
        await tester.pump();
        expect(app.time, chapters[i].still);
        expect(find.bySemanticsLabel(chapters[i].caption), findsOneWidget);
      }
      await tester.tap(find.bySemanticsLabel('Previous chapter'));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(app.time, chapters[chapters.length - 2].still);
      expect(app.playing.value, isFalse);
      expect(tester.takeException(), isNull);
      await leave(tester);
      semantics.dispose();
    });
  });
}
