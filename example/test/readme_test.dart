// The README says what the catalog says.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_example/gallery/catalog/info.dart';

import '../tool/readme.dart';

void main() {
  final String readme = File('../README.md').readAsStringSync();

  test('README.md is what the catalog writes', () {
    expect(
      withCatalog(readme),
      readme,
      reason: 'Run: dart run tool/readme.dart',
    );
  });

  test('every picture of the README is in the repository', () {
    final Iterable<RegExpMatch> all = RegExp(
      r'liquid_glass_design/main/(screenshots/[^)"\s]+)',
    ).allMatches(readme);
    expect(all, isNotEmpty);
    for (final RegExpMatch m in all) {
      expect(File('../${m[1]}').existsSync(), isTrue, reason: m[1]);
    }
    for (final ComponentInfo c in componentInfos) {
      expect(
        readme,
        contains('screenshots/kit/${c.slug}.webp'),
        reason: c.slug,
      );
    }
  });
}
