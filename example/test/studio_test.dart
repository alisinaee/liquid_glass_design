import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design_example/gallery/app.dart';
import 'package:liquid_glass_design_example/gallery/backgrounds/backgrounds.dart';
import 'package:liquid_glass_design_example/gallery/controls/code_block.dart';
import 'package:liquid_glass_design_example/gallery/studio/model.dart';
import 'package:liquid_glass_design_example/gallery/studio/stage.dart';
import 'package:liquid_glass_design_example/gallery/studio/state.dart';

void main() {
  final List<String> copied = <String>[];

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadCodeFont();
    await GlassShaderRegistry.load();
    await Wallpapers.load();
    await pumpEventQueue();
  });

  Future<void> frames(WidgetTester tester, [int n = 6]) async {
    // The backgrounds never rest, so there is no settling.
    for (int i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> open(
    WidgetTester tester, [
    String route = '/playground',
    Size size = const Size(1440, 900),
  ]) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    copied.clear();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add(
            (call.arguments as Map<Object?, Object?>)['text']! as String,
          );
        }
        return null;
      },
    );
    await tester.pumpWidget(GalleryApp(key: UniqueKey(), initialRoute: route));
    await frames(tester);
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  StudioModel modelOf(WidgetTester tester) =>
      tester.widget<StudioStage>(find.byType(StudioStage)).model;

  GlassSurface glass(WidgetTester tester, [int i = 0]) =>
      tester.widget<GlassSurface>(
        find.byWidgetPredicate(
          (Widget w) => w is GlassSurface && w.glassId == i,
        ),
      );

  // One step of the history.
  Future<void> rest(WidgetTester tester) async {
    await tester.pump(StudioModel.rest);
    await tester.pump(const Duration(milliseconds: 600));
  }

  group('address', () {
    test('nothing changed is the bare address', () {
      expect(StudioState.initial().address, '/playground');
    });

    test('everything changed comes back', () {
      StudioState s = StudioState.initial(presetOf('frost'));
      GlassOpticalSpec spec = s.spec;
      for (final SpecParam p in specParams) {
        spec = p.put(spec, p.round(p.min + (p.max - p.min) * 0.3));
      }
      s = s.copyWith(
        spec: spec,
        radius: 12,
        tint: 0x803B82F6,
        pieces: const <Piece>[
          Piece(-40, 12, 200, 100),
          Piece(90, -60, 60, 60),
          Piece(0, 0, 520, 48),
        ],
        spacing: 71,
        wallpaper: 'grid',
        speed: 2,
        playing: false,
        wipe: 0.25,
        loupe: true,
      );
      final Uri uri = Uri.parse(s.address);
      expect(StudioState.fromQuery(uri.queryParameters), s);
    });

    test('a link is short: only what differs', () {
      final StudioState s = StudioState.initial().copyWith(
        spec: presets.first.spec.copyWith(edgeBend: 90),
      );
      expect(s.address, '/playground?eb=90');
    });

    test('wrong values are left out or kept in range', () {
      final StudioState start = StudioState.initial();
      for (final String bad in <String>[
        'look=nothing&bs=abc&r=NaN&c=zz&g=1.2.3&bg=lava&v=&wipe=x&m=Infinity',
        'g=___&unknown=1&zoom=yes&still=0&bs=',
      ]) {
        expect(
          StudioState.fromQuery(Uri.parse('/p?$bad').queryParameters),
          start,
          reason: bad,
        );
      }
      final StudioState far = StudioState.fromQuery(<String, String>{
        'bs': '1e9',
        'zm': '-4',
        'r': '-1',
        'v': '50',
        'wipe': '7',
        'm': '999',
        'g': '99999.-99999.1.9999_0.0.100.100_0.0.100.100_0.0.100.100_0.0.1.1',
      });
      expect(far.spec.blurSigma, 40);
      expect(far.spec.zoom, 0.5);
      expect(far.radius, 0);
      expect(far.speed, 2);
      expect(far.wipe, 1);
      expect(far.spacing, StudioState.maxSpacing);
      expect(far.pieces.length, 4);
      expect(far.pieces.first, const Piece(900, -900, 48, 520));
    });
  });

  group('code', () {
    test('only what differs from the defaults', () {
      final StudioState s = StudioState.initial().copyWith(
        spec: const GlassOpticalSpec(blurSigma: 3, cornerExponent: 4),
        radius: 38,
        pieces: const <Piece>[Piece(0, 0, 200, 120)],
      );
      expect(s.code, '''
GlassSurface(
  spec: const GlassOpticalSpec(
    blurSigma: 3,
  ),
  cornerExponent: 4,
  child: const SizedBox(width: 200, height: 120),
)''');
      expect(
        s.copyWith(spec: const GlassOpticalSpec()).code,
        contains('spec: const GlassOpticalSpec(),'),
      );
    });

    test('says every value that was changed, and merges', () {
      for (final SpecParam p in specParams) {
        final double v = p.round(p.initial == p.max ? p.min : p.max);
        final StudioState s = StudioState.initial().copyWith(
          spec: p.put(const GlassOpticalSpec(), v),
        );
        expect(s.code, contains('${p.name}: ${number(v, p.digits)},'));
      }
      expect(StudioState.initial().code, startsWith('GlassMerge(\n'));
      final StudioState waves = StudioState.initial(presetOf('ripple'));
      expect(waves.code, startsWith('SizedBox('));
    });
  });

  testWidgets('each control changes the glass', (WidgetTester tester) async {
    await open(tester);
    final StudioModel model = modelOf(tester);
    for (final (String tab, StudioTab which) in <(String, StudioTab)>[
      ('Optics', StudioTab.optics),
      ('Light', StudioTab.light),
      ('Shape', StudioTab.shape),
    ]) {
      await tester.tap(find.text(tab));
      await frames(tester, 2);
      for (final SpecParam p in specParams) {
        if (p.tab != which) continue;
        final Finder slider = find.byWidgetPredicate(
          (Widget w) => w is GlassSlider && w.semanticsLabel == p.label,
        );
        await tester.scrollUntilVisible(
          slider,
          60,
          scrollable: find
              .descendant(
                of: find.byType(ListView).last,
                matching: find.byType(Scrollable),
              )
              .first,
        );
        final GlassSlider s = tester.widget<GlassSlider>(slider);
        expect((s.min, s.max), (p.min, p.max), reason: p.name);
        final double to = p.round(
          p.get(model.state.spec) == p.max ? p.min : p.max,
        );
        s.onChanged!(to);
        await tester.pump();
        expect(p.get(model.state.spec), to, reason: p.name);
        if (p.name == 'cornerExponent') {
          expect(glass(tester).cornerExponent, to);
        }
        expect(p.get(glass(tester).spec!), to, reason: p.name);
      }
    }
    await rest(tester);
    expect(tester.takeException(), isNull);
    await leave(tester);
  });

  testWidgets('shape: radius, tint, number and distance of the glasses', (
    WidgetTester tester,
  ) async {
    await open(tester);
    final StudioModel model = modelOf(tester);
    await tester.tap(find.text('Shape'));
    await frames(tester, 2);
    await tester.tap(find.bySemanticsLabel('Increase'));
    await frames(tester, 2);
    expect(model.state.pieces.length, 3);
    expect(glass(tester, 2).borderRadius, greaterThan(0));
    // The corners are dragged first, then the list is scrolled to the colours.
    final Piece before = model.piece;
    await tester.drag(
      find.bySemanticsLabel('Resize at the bottom right corner'),
      const Offset(40, 30),
    );
    await tester.pump();
    expect(model.piece.width, greaterThan(before.width));
    expect(model.piece.height, greaterThan(before.height));
    await tester.scrollUntilVisible(
      find.bySemanticsLabel('Tint: Blue'),
      80,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.bySemanticsLabel('Tint: Blue'));
    await tester.pump();
    expect(glass(tester).tint?.toARGB32(), 0x803B82F6);
    await rest(tester);
    await leave(tester);
  });

  testWidgets('dragging, the arrow keys, the sun and the wipe', (
    WidgetTester tester,
  ) async {
    await open(tester);
    final StudioModel model = modelOf(tester);
    final double x = model.state.pieces.first.x;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(model.state.pieces.first.x, x + 8);

    final Finder first = find.bySemanticsLabel(RegExp('^Glass 1,'));
    await tester.timedDrag(
      first,
      const Offset(-60, 40),
      const Duration(milliseconds: 600),
    );
    await rest(tester);
    expect(model.state.pieces.first.x, lessThan(x));
    expect(model.state.pieces.first.y, greaterThan(0));

    final double angle = model.state.spec.lightAngleDegrees;
    await tester.drag(
      find.bySemanticsLabel('Light angle').first,
      const Offset(80, 0),
    );
    await rest(tester);
    expect(model.state.spec.lightAngleDegrees, isNot(angle));

    await tester.tap(find.bySemanticsLabel('Compare with a plain blur'));
    await frames(tester, 2);
    expect(model.state.wipe, 0.5);
    expect(find.text('Plain blur'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Loupe on the rim, four times'));
    await frames(tester, 2);
    expect(find.byType(RawMagnifier), findsOneWidget);
    await leave(tester);
  });

  testWidgets('undo, redo, reset and the keys for them', (
    WidgetTester tester,
  ) async {
    await open(tester);
    final StudioModel model = modelOf(tester);
    final StudioState start = model.state;
    model.change(start.copyWith(radius: 10));
    await rest(tester);
    model.change(model.state.copyWith(radius: 20));
    await rest(tester);
    await tester.tap(find.bySemanticsLabel('Undo'));
    await frames(tester);
    expect(model.state.radius, 10);
    await tester.tap(find.bySemanticsLabel('Redo'));
    await frames(tester);
    expect(model.state.radius, 20);

    Future<void> command(LogicalKeyboardKey key, {bool shift = false}) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(key);
      if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await frames(tester);
    }

    await command(LogicalKeyboardKey.keyZ);
    await command(LogicalKeyboardKey.keyZ);
    expect(model.state, start);
    await command(LogicalKeyboardKey.keyZ, shift: true);
    expect(model.state.radius, 10);

    await tester.tap(find.bySemanticsLabel('Reset everything'));
    await frames(tester);
    expect(model.state, start);
    await leave(tester);
  });

  testWidgets('a look glides in, and one double click resets a value', (
    WidgetTester tester,
  ) async {
    await open(tester);
    final StudioModel model = modelOf(tester);
    await tester.tap(find.text('Looks'));
    await frames(tester, 2);
    await tester.tap(find.bySemanticsLabel('Look: Frost'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(
      model.state.spec.blurSigma,
      allOf(greaterThan(presets.first.spec.blurSigma), lessThan(36)),
    );
    await frames(tester);
    expect(model.state.spec, GlassOpticalSpec.frosted);

    await tester.tap(find.text('Optics'));
    await frames(tester, 2);
    model.change(
      model.state.copyWith(spec: model.state.spec.copyWith(blurSigma: 5)),
    );
    await tester.pump();
    await tester.tap(find.text('Blur').last);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.text('Blur').last);
    await tester.pump(const Duration(milliseconds: 60));
    expect(model.state.spec.blurSigma, 8.5);
    await rest(tester);
    await leave(tester);
  });

  testWidgets('the code, the address and the link say what is shown', (
    WidgetTester tester,
  ) async {
    await open(tester, '/playground?eb=90&bg=ribbon');
    final StudioModel model = modelOf(tester);
    expect(glass(tester).spec!.edgeBend, 90);
    expect(
      tester.widget<CodeBlock>(find.byType(CodeBlock)).code,
      model.state.code,
    );
    model.change(model.state.copyWith(radius: 22));
    await rest(tester);
    expect(
      tester.widget<CodeBlock>(find.byType(CodeBlock)).code,
      contains('borderRadius: 22,'),
    );
    await tester.tap(find.bySemanticsLabel('Share link'));
    await frames(tester, 2);
    expect(copied.last, endsWith('#/playground?eb=90&r=22&bg=ribbon'));
    expect(find.text('Link copied'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Copy code'));
    await frames(tester, 2);
    expect(copied.last, model.state.code);
    await frames(tester, 20);
    await leave(tester);
  });

  for (final Size size in const <Size>[
    Size(1440, 900),
    Size(390, 844),
    Size(320, 640),
    Size(844, 390),
    Size(1024, 768),
  ]) {
    for (final String theme in <String>['dark', 'light']) {
      testWidgets('fits $size in the $theme', (WidgetTester tester) async {
        await open(tester, '/playground?theme=$theme', size);
        for (final String tab in <String>[
          'Shape',
          'Light',
          'Looks',
          'Optics',
        ]) {
          await tester.tap(find.text(tab));
          await frames(tester, 2);
          expect(tester.takeException(), isNull, reason: tab);
        }
        await leave(tester);
      });
    }
  }

  testWidgets('the sheet of a phone has three heights', (
    WidgetTester tester,
  ) async {
    await open(tester, '/playground', const Size(390, 844));
    final Finder handle = find.bySemanticsLabel('Height of the inspector');
    final List<double> tops = <double>[tester.getTopLeft(handle).dy];
    await tester.drag(handle, const Offset(0, -300));
    await frames(tester);
    tops.add(tester.getTopLeft(handle).dy);
    await tester.drag(handle, const Offset(0, 500));
    await frames(tester);
    tops.add(tester.getTopLeft(handle).dy);
    expect(tops[1], lessThan(tops[0]));
    expect(tops[2], greaterThan(tops[0]));
    // The glass stays above the sheet.
    await tester.drag(handle, const Offset(0, -700));
    await frames(tester);
    for (final String label in <String>['^Glass 1,', '^Glass 2,']) {
      expect(
        tester.getBottomLeft(find.bySemanticsLabel(RegExp(label))).dy,
        lessThanOrEqualTo(tester.getTopLeft(handle).dy),
      );
    }
    await leave(tester);
  });
}
