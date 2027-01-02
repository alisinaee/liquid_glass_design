import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design_example/gallery/app.dart';
import 'package:liquid_glass_design_example/gallery/backgrounds/backgrounds.dart';
import 'package:liquid_glass_design_example/gallery/catalog/registry.dart';
import 'package:liquid_glass_design_example/gallery/catalog/sections.dart';
import 'package:liquid_glass_design_example/gallery/controls/code_block.dart';
import 'package:liquid_glass_design_example/gallery/controls/panel.dart';
import 'package:liquid_glass_design_example/gallery/design/later.dart';
import 'package:liquid_glass_design_example/gallery/design/scroll.dart';
import 'package:liquid_glass_design_example/gallery/pages/component.dart';
import 'package:liquid_glass_design_example/gallery/shell/nav.dart';

void main() {
  // A font or a shader that arrives while a test ends leaves a frame callback behind.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Later.enabled = false;
    await loadCodeFont();
    await GlassShaderRegistry.load();
    await Wallpapers.load();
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
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      GalleryApp(
        key: UniqueKey(),
        initialRoute: route.contains('?')
            ? route
            : '$route?theme=${brightness.name}',
      ),
    );
    // The backgrounds never rest, so there is no settling.
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  // The switch of the views on the page of a component.
  Finder viewButton(String label) => find.descendant(
    of: find.byType(GlassSegmentedControl<ComponentView>),
    matching: find.text(label),
  );

  test('every address is used once', () {
    final Set<String> slugs = <String>{
      for (final Component c in components) c.slug,
    };
    expect(slugs.length, components.length);
    expect(slugs.length, 53);
    for (final String taken in <String>[
      'hero',
      'components',
      'examples',
      'playground',
      'shot',
    ]) {
      expect(slugs, isNot(contains(taken)));
    }
  });

  test('the data of the components needs no widget', () {
    for (final String file in <String>['lib/gallery/catalog/info.dart']) {
      expect(File(file).readAsStringSync(), isNot(contains('\nimport ')));
    }
    for (final Component c in components) {
      expect(c.info.summary, isNotEmpty, reason: c.slug);
      expect(c.info.code, isNotEmpty, reason: c.slug);
      expect(c.info.apple, isNotEmpty, reason: c.slug);
      if (c.spec != null) {
        expect(c.info.properties, isNotEmpty, reason: c.slug);
        expect(c.info.dos, isNotEmpty, reason: c.slug);
      }
    }
  });

  test('the code of a component says what its controls say', () {
    final Component button = componentOf('button')!;
    expect(button.spec!.code(button.spec!.defaults), '''
GlassButton(
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)''');
    for (final Component c in components.where((c) => c.spec != null)) {
      for (final v in c.spec!.variants) {
        final String code = c.spec!.code(c.spec!.valuesOf(v));
        expect(code, isNotEmpty, reason: '${c.slug} ${v.name}');
      }
    }
  });

  // The catalog is built with the kit: no Material control that the kit has.
  test('the catalog uses no Material control that the kit offers', () {
    final RegExp material = RegExp(
      r'(?<![A-Za-z])(TextButton|ElevatedButton|FilledButton|OutlinedButton|'
      r'IconButton|FloatingActionButton|InkWell|InkResponse|Switch|Slider|'
      r'Checkbox|Radio|Chip|ChoiceChip|FilterChip|ActionChip|InputChip|TabBar|'
      r'AppBar|SliverAppBar|NavigationBar|NavigationRail|BottomNavigationBar|'
      r'Drawer|SegmentedButton|TextField|TextFormField|SearchBar|SnackBar|'
      r'AlertDialog|SimpleDialog|BottomSheet|PopupMenuButton|DropdownButton|'
      r'DropdownMenu|MenuAnchor|CircularProgressIndicator|'
      r'LinearProgressIndicator|Card|ListTile|Badge|Tooltip|'
      r'showDialog|showModalBottomSheet|showSearch)(\.adaptive)?(<[^>]*>)?\(',
    );
    final List<String> found = <String>[];
    for (final FileSystemEntity f in Directory(
      'lib/gallery',
    ).listSync(recursive: true)) {
      // The data holds code as text.
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.endsWith('info.dart')) continue;
      final String text = f.readAsStringSync().replaceAll(
        RegExp(r"'''.*?'''", dotAll: true),
        "''",
      );
      for (final RegExpMatch m in material.allMatches(text)) {
        found.add('${f.path}: ${m[0]}');
      }
    }
    expect(found, isEmpty);
  });

  for (final Brightness brightness in Brightness.values) {
    for (final Size size in const <Size>[
      Size(320, 640),
      Size(768, 900),
      Size(1440, 900),
    ]) {
      testWidgets(
        'every page fits ${size.width.round()} px in ${brightness.name}',
        (WidgetTester tester) async {
          for (final String route in <String>[
            '/',
            '/components',
            '/examples',
            '/examples/music',
            '/playground',
            for (final Component c in components) ...<String>[
              '/${c.slug}',
              '/${c.slug}?view=playground&theme=${brightness.name}',
            ],
            '/button?view=code&theme=${brightness.name}',
            '/button?view=guidelines&theme=${brightness.name}',
          ]) {
            await open(tester, route, size, brightness);
            expect(tester.takeException(), isNull, reason: route);
          }
          await leave(tester);
        },
      );
    }

    testWidgets('every bare picture fits in ${brightness.name}', (
      WidgetTester tester,
    ) async {
      for (final String slug in <String>[
        for (final Component c in components) c.slug,
        'hero',
      ]) {
        await open(
          tester,
          '/shot/$slug?theme=${brightness.name}',
          const Size(480, 320),
        );
        expect(tester.takeException(), isNull, reason: slug);
        expect(find.bySemanticsLabel('Source on GitHub'), findsNothing);
      }
      await leave(tester);
    });
  }

  testWidgets('the sidebar opens a component, Back returns', (
    WidgetTester tester,
  ) async {
    await open(tester, '/components', const Size(1440, 900));
    expect(find.text('Foundations'), findsWidgets);
    expect(find.text('Menus and actions'), findsWidgets);
    await tester.tap(find.widgetWithText(GlassPressable, 'GlassMerge').first);
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.tap(viewButton('Playground'));
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Properties'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Back'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Properties'), findsNothing);
    await leave(tester);
  });

  testWidgets('a control changes the component and its code', (
    WidgetTester tester,
  ) async {
    await open(
      tester,
      '/button?view=playground&theme=dark',
      const Size(1440, 900),
    );
    Future<void> wait() async {
      for (int i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await tester.tap(find.bySemanticsLabel('Preset: Prominent'));
    await wait();
    await tester.tap(find.text('Code').last);
    await wait();
    expect(
      find.textContaining('GlassButtonVariant', findRichText: true),
      findsWidgets,
    );
    await leave(tester);
  });

  testWidgets('on a phone the controls are in a sheet, and tabs navigate', (
    WidgetTester tester,
  ) async {
    await open(
      tester,
      '/slider?view=playground&theme=dark',
      const Size(390, 844),
    );
    expect(find.text('Divisions'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Inspect the properties'));
    for (int i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Divisions'), findsOneWidget);
    await tester.tapAt(const Offset(20, 40));
    for (int i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.tap(find.bySemanticsLabel('Playground').last);
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Playground'), findsWidgets);
    await leave(tester);
  });

  testWidgets('the view of a component is in its address', (
    WidgetTester tester,
  ) async {
    Future<void> wait() async {
      // The page builds on below the screen while nothing moves.
      for (int i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Uri address() =>
        SiteNav.of(tester.element(find.byType(ComponentPage))).location;

    // An old address opens the examples.
    await open(tester, '/button', const Size(1440, 900));
    await wait();
    expect(find.text('Variations', skipOffstage: false), findsOneWidget);
    expect(find.byType(ControlsPanel), findsNothing);
    for (final ComponentView view in <ComponentView>[
      ComponentView.playground,
      ComponentView.code,
      ComponentView.guidelines,
    ]) {
      await tester.tap(viewButton(view.label));
      await wait();
      expect(address().queryParameters['view'], view.name);
    }
    expect(find.text('Apple counterpart'), findsOneWidget);
    await tester.tap(viewButton('Examples'));
    await wait();
    await leave(tester);
  });

  test('every component stands in exactly one part of the catalog', () {
    final List<String> placed = <String>[
      for (final CatalogSection s in CatalogSection.values)
        for (final Component c in s.components) c.slug,
    ];
    expect(placed.toSet().length, placed.length);
    expect(placed.length, components.length);
    for (final CatalogSection s in CatalogSection.values) {
      for (final String slug in s.slugs) {
        expect(componentOf(slug), isNotNull, reason: slug);
      }
    }
  });

  testWidgets('a look is kept in the address and said in the code', (
    WidgetTester tester,
  ) async {
    Future<void> wait() async {
      for (int i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Uri address() =>
        SiteNav.of(tester.element(find.byType(ComponentPage))).location;

    await open(
      tester,
      '/button?view=playground&look=frost',
      const Size(1440, 900),
    );
    await wait();
    expect(find.text('Look'), findsOneWidget);
    await tester.tap(viewButton('Code'));
    await wait();
    expect(
      find.textContaining('The Frost look', findRichText: true),
      findsOneWidget,
    );
    await tester.tap(viewButton('Playground'));
    await wait();
    await tester.tap(find.bySemanticsLabel('The stage’s own look'));
    await wait();
    expect(address().queryParameters, isNot(contains('look')));

    // Presets that only step through one choice are left to its row.
    await open(tester, '/variants?view=playground', const Size(1440, 900));
    await wait();
    expect(find.text('Presets'), findsNothing);
    expect(find.text('Properties'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('Ctrl K searches and Enter opens', (WidgetTester tester) async {
    await open(tester, '/', const Size(1440, 900));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    for (int i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.enterText(find.byType(EditableText), 'stepper');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('One step down or up.'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('a wheel glides, a trackpad moves at once', (
    WidgetTester tester,
  ) async {
    final SmoothScrollController scroll = SmoothScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ListView(
          controller: scroll,
          children: const <Widget>[SizedBox(height: 4000)],
        ),
      ),
    );
    Future<void> turn(double by, PointerDeviceKind kind) async {
      final TestPointer pointer = TestPointer(1, kind);
      pointer.hover(const Offset(100, 100));
      await tester.sendEventToBinding(pointer.scroll(Offset(0, by)));
    }

    await turn(300, PointerDeviceKind.mouse);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final double early = scroll.offset;
    expect(early, greaterThan(0));
    expect(early, lessThan(200));
    // A second turn adds to where it was going.
    await turn(300, PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(scroll.offset, moreOrLessEquals(600, epsilon: 1));

    await turn(-100, PointerDeviceKind.trackpad);
    expect(scroll.offset, moreOrLessEquals(500, epsilon: 1));
  });
}
