// What the catalog says is true: the code compiles, the property tables match the source,
// and every control of every page works.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design_example/gallery/app.dart';
import 'package:liquid_glass_design_example/gallery/backgrounds/backgrounds.dart';
import 'package:liquid_glass_design_example/gallery/catalog/registry.dart';
import 'package:liquid_glass_design_example/gallery/controls/code_block.dart';
import 'package:liquid_glass_design_example/gallery/controls/controls.dart';
import 'package:liquid_glass_design_example/gallery/controls/panel.dart';

/// Every value a control can be set to, or the ends and the middle of its range.
List<Object> _choices(Control<Object> c) => switch (c) {
  ChoiceControl() => c.options.keys.toList(),
  NumberControl() => <Object>[c.min, (c.min + c.max) / 2, c.max],
  CountControl() => <Object>[c.min, c.max],
  FlagControl() => <Object>[true, false],
  ColourControl() => c.options.keys.toList(),
};

/// The code the pages can show: the examples, every variant, every control on its own, and
/// all controls together at their first and at their last value.
Set<String> _codes() => <String>{
  for (final Component c in components) ...<String>{
    c.info.code,
    for (final Variant v in c.spec!.variants) c.spec!.code(c.spec!.valuesOf(v)),
    for (final Control<Object> k in c.spec!.controls)
      for (final Object to in _choices(k))
        c.spec!.code(c.spec!.defaults.set(k.id, to)),
    for (final bool last in <bool>[false, true])
      c.spec!.code(
        Values(<String, Object>{
          ...c.spec!.defaults.map,
          for (final Control<Object> k in c.spec!.controls)
            k.id: last ? _choices(k).last : _choices(k).first,
        }),
      ),
  },
};

// The names that the examples take for granted.
const String _host = '''
// Written by catalog_test.dart from the catalog; `flutter analyze` compiles it.
// Do not edit. To write it again: UPDATE_SNIPPETS=1 flutter test test/catalog_test.dart
// ignore_for_file: type=lint, unused_local_variable, unused_element, dead_code
// dart format off
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

class PlaylistPicker extends StatelessWidget {
  const PlaylistPicker({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox();
}

class NoteView extends StatelessWidget {
  const NoteView({super.key, required this.note});
  final Object note;
  @override
  Widget build(BuildContext context) => const SizedBox();
}

abstract class Snippets extends State<StatefulWidget> {
  late AnimationController controller;
  late List<Widget> rows;
  late List<IconData> icons;
  late Widget child;
  late Set<String> chosen;
  late bool open, wifi, music, scrollingDown, hidden, valid;
  late double volume, guests;
  late DateTime due;
  late Color colour;
  late int view, page, index;
  late String query;
  late Object current;
  void toggle([String? name]) {}
  void remove(String name) {}
  void save() {}
  void back() {}
  void more() {}
  void done() {}
  void share() {}
  void favourite() {}
  void delete() {}
  void duplicate() {}
  void copy() {}
  void rename() {}
  void undo() {}
  void openSearch() {}
  void openMail() {}
  void openAlbum() {}
  void openBluetooth() {}
  void bold() {}
  void italic() {}
''';

String _snippetFile() {
  final StringBuffer out = StringBuffer(_host);
  int i = 0;
  for (final String code in _codes()) {
    // Statements end with a semicolon; everything else is one expression.
    final String type = code.contains('return ') ? 'Object?' : 'void';
    out.write(
      code.trimRight().endsWith(';')
          ? '\n  Future<$type> s${i++}() async {\n$code\n  }\n'
          : '\n  Object? s${i++}() => $code\n  ;\n',
    );
  }
  out.write('}\n');
  return out.toString();
}

/// The parameters of the constructors or of the function called [name] in the package.
Map<String, (String?, String)> _parameters(String name) {
  final String source = <String>[
    // A disk lists files in an order of its own.
    for (final FileSystemEntity f in Directory(
      '../lib/src',
    ).listSync(recursive: true)..sort((a, b) => a.path.compareTo(b.path)))
      if (f is File && f.path.endsWith('.dart')) f.readAsStringSync(),
  ].join('\n').replaceAll(RegExp(r'//[^\n]*'), '');
  final Map<String, (String?, String)> found = <String, (String?, String)>{};
  final RegExp start = RegExp(
    name.startsWith('show')
        ? '\\b$name(?:<\\w+>)?\\(()\\{'
        : '^\\s*(?:const )?$name(?:\\.\\w+)?\\(((?:\\s*this\\.\\w+,)*)\\s*\\{',
    multiLine: true,
  );
  for (final RegExpMatch m in start.allMatches(source)) {
    int depth = 1;
    int from = m.end;
    final List<String> parts = <String>[];
    for (int i = m.end; depth > 0; i++) {
      final String c = source[i];
      if ('([{<'.contains(c)) depth++;
      if (')]}>'.contains(c)) depth--;
      if ((c == ',' && depth == 1) || depth == 0) {
        parts.add(source.substring(from, i).trim());
        from = i + 1;
      }
    }
    // The ones given by place come first and are always asked for.
    parts.insertAll(0, <String>[
      for (final RegExpMatch p in RegExp(r'this\.\w+').allMatches(m[1]!))
        'required ${p[0]}',
    ]);
    for (final String part in parts.where((String p) => p.isNotEmpty)) {
      final List<String> sides = part.split(' = ');
      final bool required = sides.first.startsWith('required ');
      final String head = sides.first.replaceFirst('required ', '');
      final String id = RegExp(r'\w+$').firstMatch(head)![0]!;
      String? type = head.substring(0, head.length - id.length).trim();
      type = type.replaceAll(RegExp(r'(this|super)\.$'), '').trim();
      if (type.isEmpty) {
        // The type of the field of the same name.
        final int at = source.lastIndexOf(
          RegExp('class $name\\b'),
          source.length,
        );
        // Only in the class itself: another one may have a field of that name.
        final int end = at < 0 ? -1 : source.indexOf('\n}', at);
        type = RegExp(
          '^  (?:final )?([A-Z\\w](?:[^=;(]|Function\\([^)]*\\))*?) $id(?:;| =|,)',
          multiLine: true,
        ).firstMatch(source.substring(at < 0 ? 0 : at, end < 0 ? null : end))?[1];
        // `double lift, press;` declares two.
        type = type?.replaceFirst(RegExp(r' \w+,.*$'), '');
      }
      final String value = required
          ? 'required'
          : sides.length > 1
          ? sides[1].replaceFirst('const ', '').trim()
          : 'null';
      // A private constant is shown as what it stands for.
      final String? meant = value.startsWith('_')
          ? RegExp(
              'const \\w+ $value = (?:const )?([^;]+);',
            ).firstMatch(source)?.group(1)
          : null;
      found.putIfAbsent(id, () => (type, meant ?? value));
    }
  }
  return found;
}

/// Where the parameters of a component are, if not under its name.
const Map<String, String> _sources = <String, String>{
  'variants': 'GlassOpticalSpec',
  'tint': 'GlassSurface',
  'corners': 'SuperellipseBorder',
  'morph': 'GlassSurface',
  'popover': 'showGlassPopover',
  'tilt': 'GlassTilt',
  'neon': 'NeonPath',
};

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadCodeFont();
    await GlassShaderRegistry.load();
    await Wallpapers.load();
    await pumpEventQueue();
  });

  test('every example compiles: the file analyzed with the app is current', () {
    final File file = File('test/snippets.g.dart');
    final String now = _snippetFile();
    if (Platform.environment['UPDATE_SNIPPETS'] == '1') {
      file.writeAsStringSync(now);
    }
    expect(file.readAsStringSync() == now, isTrue, reason: 'write it again');
  });

  test('every component is fully described and matches the source', () {
    for (final Component c in components) {
      final ComponentInfo info = c.info;
      expect(c.spec, isNotNull, reason: c.slug);
      expect(c.spec!.controls.length, inInclusiveRange(3, 9), reason: c.slug);
      expect(c.spec!.variants.length, inInclusiveRange(3, 5), reason: c.slug);
      expect(info.summary.length, lessThanOrEqualTo(40), reason: c.slug);
      expect(info.properties, isNotEmpty, reason: c.slug);
      expect(info.dos, isNotEmpty, reason: c.slug);
      expect(info.donts, isNotEmpty, reason: c.slug);
      for (final ComponentProperty p in info.properties) {
        // `Other.name` is a value of another class of the same page.
        final List<String> name = p.name.split('.');
        final Map<String, (String?, String)> real = _parameters(
          name.length > 1 ? name.first : _sources[c.slug] ?? info.name,
        );
        final String at = '${c.slug}.${p.name}';
        expect(real, contains(name.last), reason: at);
        final (String? type, String value) = real[name.last]!;
        if (type != null) expect(p.type, type, reason: at);
        // An enum may be named without its type.
        expect(
          value == p.value || value.endsWith('.${p.value}'),
          isTrue,
          reason: '$at: ${p.value} is not $value',
        );
      }
    }
  });

  Future<void> wait(WidgetTester tester, [int turns = 3]) async {
    for (int i = 0; i < turns; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> open(
    WidgetTester tester,
    String slug,
    Size size,
    Brightness brightness, [
    String view = 'playground',
  ]) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      GalleryApp(
        key: UniqueKey(),
        initialRoute: '/$slug?theme=${brightness.name}&view=$view',
      ),
    );
    await wait(tester, 4);
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 12));
  }

  for (final Brightness brightness in Brightness.values) {
    for (final Size size in const <Size>[Size(390, 844), Size(1440, 900)]) {
      for (final Component c in components) {
        testWidgets(
          '${c.slug}: every control works at ${size.width.round()} px in ${brightness.name}',
          (WidgetTester tester) async {
            final List<String> wrong = <String>[];
            await open(tester, c.slug, size, brightness);
            expect(tester.takeException(), isNull, reason: c.slug);
            if (size.width < 720) {
              await tester.tap(find.bySemanticsLabel('Inspect the properties'));
              await wait(tester);
            }
            final PlaygroundController controller = tester
                .widget<ControlsPanel>(find.byType(ControlsPanel))
                .controller;
            Future<void> check(String what) async {
              await wait(tester, 2);
              final Object? error = tester.takeException();
              if (error != null) wrong.add('${c.slug} $what: $error');
            }

            for (final Variant v in c.spec!.variants) {
              controller.apply(v);
              await check(v.name);
            }
            controller.reset();
            for (final Control<Object> k in c.spec!.controls) {
              for (final Object to in _choices(k)) {
                controller.set(k.id, to);
                await check('${k.id} = $to');
              }
              controller.reset();
            }

            expect(wrong, isEmpty);
            await leave(tester);
          },
        );
      }
    }
  }

  testWidgets('what comes over the screen opens for real from its stage', (
    WidgetTester tester,
  ) async {
    const Map<String, (String, String)> openers = <String, (String, String)>{
      'popover': ('Storage', 'Photos 31 GB, music 12 GB'),
      'sheet': ('Open the sheet', 'Add to a playlist'),
      'alert': ('Show the alert', 'Allow notifications?'),
      'action-sheet': ('Show the actions', 'Duplicate'),
      'toast': ('Show the toast', 'Moved to Archive'),
      'menu-button': ('Actions', 'Rename'),
    };
    for (final MapEntry<String, (String, String)> e in openers.entries) {
      await open(tester, e.key, const Size(1440, 900), Brightness.dark);
      final Finder there = find.text(e.value.$2);
      final Finder button = find.widgetWithText(
        e.key == 'menu-button' ? GlassPressable : GlassButton,
        e.value.$1,
      );
      final int before = there.evaluate().length;
      await tester.tap(button.first);
      await wait(tester);
      expect(there.evaluate().length, greaterThan(before), reason: e.key);
      expect(tester.takeException(), isNull, reason: e.key);
    }
    await open(tester, 'context-menu', const Size(1440, 900), Brightness.dark);
    final int before = find.text('Rename').evaluate().length;
    await tester.tap(find.byIcon(Icons.sailing_rounded));
    await wait(tester);
    expect(find.text('Rename').evaluate().length, greaterThan(before));
    await leave(tester);
  });

  testWidgets('the effects can be played with', (WidgetTester tester) async {
    PlaygroundController controller() =>
        tester.widget<ControlsPanel>(find.byType(ControlsPanel)).controller;

    await open(tester, 'light', const Size(1440, 900), Brightness.dark);
    await tester.drag(
      find.bySemanticsLabel('Drag around to move the light'),
      const Offset(0, 90),
    );
    await wait(tester);
    expect(controller().value.number('angle'), isNot(325));

    await open(tester, 'neon', const Size(1440, 900), Brightness.dark);
    await tester.drag(
      find.bySemanticsLabel('Drag the light round the glass'),
      const Offset(60, 40),
    );
    await wait(tester);
    expect(controller().value.number('angle'), isNot(250));

    await open(tester, 'morph', const Size(1440, 900), Brightness.dark);
    await tester.tap(find.bySemanticsLabel('Close the tools'));
    await wait(tester);
    expect(controller().value.flag('open'), isFalse);

    await open(tester, 'springs', const Size(1440, 900), Brightness.dark);
    final Finder puck = find.bySemanticsLabel('Glass on a spring');
    final Offset home = tester.getCenter(puck);
    await tester.fling(puck, const Offset(-120, -60), 900);
    await wait(tester, 30);
    expect((tester.getCenter(puck) - home).distance, lessThan(2));

    await open(tester, 'scroll-edge', const Size(1440, 900), Brightness.dark);
    await tester.drag(find.text('Studio Lumen'), const Offset(0, -80));
    await wait(tester);
    expect(tester.takeException(), isNull);
    await leave(tester);
  });
}
