import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design_example/gallery/app.dart';
import 'package:liquid_glass_design_example/gallery/backgrounds/backgrounds.dart';
import 'package:liquid_glass_design_example/gallery/controls/code_block.dart';
import 'package:liquid_glass_design_example/gallery/controls/look_picker.dart';
import 'package:liquid_glass_design_example/gallery/controls/rows.dart';
import 'package:liquid_glass_design_example/gallery/studio/feel.dart';
import 'package:liquid_glass_design_example/gallery/studio/model.dart';
import 'package:liquid_glass_design_example/gallery/studio/stage.dart';
import 'package:liquid_glass_design_example/gallery/studio/state.dart';
import 'package:liquid_glass_design_example/gallery/studio/subjects.dart';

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
        subject: StudioSubject.player,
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
      expect(
        StudioState.initial().copyWith(subject: StudioSubject.card).address,
        '/playground?on=card',
      );
    });

    test('wrong values are left out or kept in range', () {
      final StudioState start = StudioState.initial();
      for (final String bad in <String>[
        'look=nothing&bs=abc&r=NaN&c=zz&g=1.2.3&bg=lava&v=&wipe=x&m=Infinity',
        'g=___&unknown=1&zoom=yes&still=0&bs=&on=nothing',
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

  group('looks', () {
    test('sixteen to twenty, in four groups, all unlike each other', () {
      expect(presets.length, inInclusiveRange(16, 20));
      expect(
        <String>{for (final Preset p in presets) p.id}.length,
        presets.length,
      );
      for (final PresetGroup g in PresetGroup.values) {
        expect(
          presets.where((Preset p) => p.group == g).length,
          greaterThan(3),
        );
      }
      expect(
        <Object>{
          for (final Preset p in presets) (p.spec, p.radius, p.tint),
        }.length,
        presets.length,
      );
      for (final Preset p in presets) {
        expect(p.note.split(' ').length, inInclusiveRange(2, 4), reason: p.id);
        final StudioState s = StudioState.initial(p);
        expect(
          StudioState.fromQuery(Uri.parse(s.address).queryParameters),
          s,
          reason: p.id,
        );
      }
    });

    test('links of earlier looks still open', () {
      const Map<String, String> then = <String, String>{
        'clear': 'clear',
        'frost': 'frost',
        'droplet': 'droplet',
        'prism': 'prism',
        'loupe': 'magnifier',
        'ripple': 'ripple',
        'vortex': 'vortex',
        'ios': 'regular',
        'milk': 'milk',
        'smoke': 'smoke',
        'deep': 'deep',
      };
      for (final MapEntry<String, String> e in then.entries) {
        final StudioState s = StudioState.fromQuery(<String, String>{
          'look': e.key,
          'eb': '90',
        });
        expect(s.preset, e.value, reason: e.key);
        expect(s.spec.edgeBend, 90, reason: e.key);
      }
    });

    test('a look is a whole scene, and keeps a subject chosen by hand', () {
      final Preset grape = presetOf('grape');
      final StudioState s = StudioState.initial().withPreset(grape);
      expect(s.pieces, grape.pieces);
      expect(s.spacing, grape.spacing);
      expect(s.wallpaper, grape.wallpaper);
      expect(
        StudioState.initial()
            .copyWith(subject: StudioSubject.card)
            .withPreset(grape)
            .subject,
        StudioSubject.card,
      );
    });
  });

  group('feel', () {
    test('goes where it is put and is read back', () {
      for (final Feel f in feels) {
        for (final double to in <double>[0, 35, 60, 100]) {
          final GlassOpticalSpec spec = f.apply(presets.first.spec, to);
          expect(f.of(spec), closeTo(to, 2), reason: '${f.label} $to');
        }
        final GlassOpticalSpec moved = f.apply(presets.first.spec, 90);
        expect(f.changed(moved, presets.first.spec), isTrue);
        expect(
          f.restore(moved, presets.first.spec),
          presets.first.spec,
          reason: f.label,
        );
        for (final String key in f.keys) {
          expect(specParam(key).name, key);
        }
      }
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
      final StudioState card = StudioState.initial().copyWith(
        subject: StudioSubject.card,
        radius: 200,
        tint: 0x80F43F5E,
      );
      expect(card.code, startsWith('AppleTheme(\n'));
      expect(card.code, contains('glass: const GlassOpticalSpec('));
      expect(card.code, contains('borderRadius: 56,'));
      expect(card.code, contains('tint: const Color(0x80F43F5E),'));
      final StudioState waves = StudioState.initial().copyWith(
        spec: presetOf('ripple').spec,
      );
      expect(waves.code, startsWith('SizedBox('));
    });
  });

  Finder listOfValues() => find
      .descendant(
        of: find.byKey(const ValueKey<StudioTab>(StudioTab.adjust)),
        matching: find.byType(Scrollable),
      )
      .first;

  Future<void> reach(WidgetTester tester, Finder what) async {
    await tester.scrollUntilVisible(what, 120, scrollable: listOfValues());
    await Scrollable.ensureVisible(tester.element(what), alignment: 0.5);
    await tester.pump();
  }

  Finder slider(String label) => find.byWidgetPredicate(
    (Widget w) => w is GlassSlider && w.semanticsLabel == label,
  );

  testWidgets('every value can still be changed, folded away', (
    WidgetTester tester,
  ) async {
    await open(tester);
    final StudioModel model = modelOf(tester);
    await tester.tap(find.text('Adjust'));
    await frames(tester, 2);
    expect(slider('Edge bend'), findsNothing);
    await reach(tester, find.bySemanticsLabel('All values'));
    await tester.tap(find.bySemanticsLabel('All values'));
    await frames(tester, 2);
    final List<String> groups = <String>[
      ...<String>{for (final SpecParam p in specParams) p.group},
    ];
    Finder fold(String title) => find
        .descendant(
          of: find.byWidgetPredicate(
            (Widget w) => w is Fold && w.title == title,
          ),
          matching: find.bySemanticsLabel(title),
        )
        .first;
    for (final String group in groups) {
      await reach(tester, fold(group));
      await tester.tap(fold(group));
      await frames(tester, 2);
      for (final SpecParam p in specParams) {
        if (p.group != group) continue;
        await reach(tester, slider(p.label));
        final GlassSlider s = tester.widget<GlassSlider>(slider(p.label));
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
      await reach(tester, fold(group));
      await tester.tap(fold(group));
      await frames(tester, 2);
    }
    await rest(tester);
    expect(tester.takeException(), isNull);
    await leave(tester);
  });

  testWidgets('the five feel sliders drive the glass, in one undo step', (
    WidgetTester tester,
  ) async {
    await open(tester);
    final StudioModel model = modelOf(tester);
    await tester.tap(find.text('Adjust'));
    await frames(tester, 2);
    for (final Feel f in feels) {
      await reach(tester, slider(f.label));
      expect(
        tester.widget<GlassSlider>(slider(f.label)).value,
        f.of(model.state.spec),
      );
      final GlassOpticalSpec before = model.state.spec;
      tester.widget<GlassSlider>(slider(f.label)).onChanged!(90);
      await rest(tester);
      expect(glass(tester).spec, f.apply(before, 90), reason: f.label);
      model.undo();
      await frames(tester);
      expect(model.state.spec, before, reason: f.label);
    }
    await leave(tester);
  });

  testWidgets('shape: radius, tint, number and distance of the glasses', (
    WidgetTester tester,
  ) async {
    await open(tester);
    final StudioModel model = modelOf(tester);
    await tester.tap(find.text('Adjust'));
    await frames(tester, 2);
    // The corners are dragged first, then the list is scrolled.
    final Piece before = model.piece;
    await tester.drag(
      find.bySemanticsLabel('Resize at the bottom right corner'),
      const Offset(40, 30),
    );
    await tester.pump();
    expect(model.piece.width, greaterThan(before.width));
    expect(model.piece.height, greaterThan(before.height));
    await reach(tester, find.bySemanticsLabel('Tint: Blue'));
    await tester.tap(find.bySemanticsLabel('Tint: Blue'));
    await tester.pump();
    expect(glass(tester).tint?.toARGB32(), 0x803B82F6);
    await reach(tester, find.bySemanticsLabel('Increase'));
    await tester.tap(find.bySemanticsLabel('Increase'));
    await frames(tester, 2);
    expect(model.state.pieces.length, 3);
    expect(glass(tester, 2).borderRadius, greaterThan(0));
    await rest(tester);
    await leave(tester);
  });

  testWidgets('the subjects put real controls on the look', (
    WidgetTester tester,
  ) async {
    await open(tester);
    final StudioModel model = modelOf(tester);
    for (final (String name, Type made) in <(String, Type)>[
      ('Card', GlassSurface),
      ('Controls', GlassTabBar),
      ('Player', GlassSlider),
    ]) {
      await tester.tap(find.text(name));
      await frames(tester, 2);
      expect(model.state.subject.label, name);
      expect(
        find.descendant(
          of: find.byType(SubjectView),
          matching: find.byType(made),
        ),
        findsWidgets,
        reason: name,
      );
      // No hold on shapes that are not there.
      expect(find.bySemanticsLabel(RegExp('^Glass 1,')), findsNothing);
      expect(find.bySemanticsLabel('Compare with a plain blur'), findsNothing);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.tap(find.text('Shapes'));
    await rest(tester);
    model.undo();
    await frames(tester);
    expect(model.state.subject, StudioSubject.player);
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

  testWidgets('a glass is marked for the keyboard, never outlined', (
    WidgetTester tester,
  ) async {
    await open(tester);
    double marks(Finder grip) => tester
        .widget<AnimatedOpacity>(
          find.descendant(
            of: grip,
            matching: find.byKey(const ValueKey<String>('marks')),
          ),
        )
        .opacity;
    final Finder first = find.bySemanticsLabel(RegExp('^Glass 1,'));
    await tester.tap(first);
    await frames(tester, 2);
    expect(marks(first), 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await frames(tester, 2);
    expect(marks(first), 1);
    await tester.timedDrag(
      first,
      const Offset(-40, 0),
      const Duration(milliseconds: 600),
    );
    await rest(tester);
    expect(marks(first), 0);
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

  testWidgets('a look glides in, and one press resets a value', (
    WidgetTester tester,
  ) async {
    await open(tester);
    final StudioModel model = modelOf(tester);
    await tester.tap(find.bySemanticsLabel('Look: Frost'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(
      model.state.spec.blurSigma,
      allOf(greaterThan(presets.first.spec.blurSigma), lessThan(36)),
    );
    await frames(tester);
    expect(model.state.spec, presetOf('frost').spec);
    // One step back, the whole scene with it.
    model.undo();
    await frames(tester);
    expect(model.state, StudioState.initial());
    model.redo();
    await frames(tester);

    await tester.tap(find.text('Adjust'));
    await frames(tester, 2);
    model.change(
      model.state.copyWith(spec: model.state.spec.copyWith(blurSigma: 5)),
    );
    await tester.pump();
    final Finder reset = find.bySemanticsLabel(RegExp('^Reset Clarity'));
    await tester.tap(reset);
    await tester.pump(const Duration(milliseconds: 60));
    expect(model.state.spec.blurSigma, presetOf('frost').spec.blurSigma);
    await rest(tester);
    await leave(tester);
  });

  testWidgets('the code, the address and the link say what is shown', (
    WidgetTester tester,
  ) async {
    await open(tester, '/playground?eb=90&bg=ribbon');
    final StudioModel model = modelOf(tester);
    expect(glass(tester).spec!.edgeBend, 90);
    await tester.tap(find.text('Code'));
    await frames(tester, 2);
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
    Size(360, 740),
    Size(1600, 1000),
    Size(844, 390),
    Size(1024, 768),
  ]) {
    for (final String theme in <String>['dark', 'light']) {
      testWidgets('fits $size in the $theme', (WidgetTester tester) async {
        await open(tester, '/playground?theme=$theme', size);
        for (final String tab in <String>[
          'Adjust',
          'Code',
          'Looks',
          'Card',
          'Controls',
          'Player',
          'Shapes',
        ]) {
          await tester.tap(find.text(tab).first);
          await frames(tester, 2);
          expect(tester.takeException(), isNull, reason: tab);
        }
        await leave(tester);
      });
    }
  }

  testWidgets('a phone opens on a strip of looks, with the stage above', (
    WidgetTester tester,
  ) async {
    await open(tester, '/playground', const Size(390, 844));
    expect(find.byType(LookPicker), findsOneWidget);
    expect(tester.getTopLeft(find.byType(LookPicker)).dy, greaterThan(422));
    await tester.tap(find.bySemanticsLabel('Look: Regular'));
    await frames(tester);
    expect(modelOf(tester).state.preset, 'regular');
    await leave(tester);
  });

  testWidgets('the sheet of a phone has three heights', (
    WidgetTester tester,
  ) async {
    await open(tester, '/playground', const Size(390, 844));
    final Finder handle = find.bySemanticsLabel('Height of the inspector');
    final List<double> tops = <double>[tester.getTopLeft(handle).dy];
    // It opens at the lowest; two steps up, and all the way down again.
    for (final double by in <double>[-130, -130, 600]) {
      await tester.drag(handle, Offset(0, by));
      await frames(tester);
      tops.add(tester.getTopLeft(handle).dy);
    }
    expect(tops[1], lessThan(tops[0]));
    expect(tops[2], lessThan(tops[1]));
    expect(tops[3], tops[0]);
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
