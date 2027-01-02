// Draws the pictures of the guide into GUIDE_OUT; make.dart runs it and encodes them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'kit.dart';
import 'more.dart';
import 'motion.dart';
import 'pairs.dart';
import 'structure.dart';

const String _only = String.fromEnvironment('GUIDE_ONLY');
const String _out = String.fromEnvironment('GUIDE_OUT');

void main() {
  final List<Picture> all = <Picture>[
    ...structure,
    ...motion,
    ...pairs,
    ...more,
  ];
  final List<String> only = _only
      .split(',')
      .where((String s) => s != '')
      .toList();
  for (final Picture picture in all) {
    if (only.isNotEmpty && !only.any(picture.name.contains)) continue;
    testWidgets(picture.name, (WidgetTester tester) async {
      if (_out.isEmpty) return markTestSkipped('Run tool/guide/make.dart.');
      final Directory d = Directory('$_out/${picture.name}');
      if (d.existsSync()) d.deleteSync(recursive: true);
      d.createSync(recursive: true);
      await loadFonts(tester);
      await picture.draw(Stage(tester, d));
      addTearDown(tester.view.reset);
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
