import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

const Key _accessory = Key('accessory');

Widget _bar(double progress, String search) => GlassTabBar(
  minimizeProgress: progress,
  currentIndex: 1,
  onTap: (_) {},
  items: <GlassTabItem>[
    for (final String label in <String>['Home', 'Library', 'Radio'])
      GlassTabItem(label: label, icon: const SizedBox.square(dimension: 18)),
  ],
  search: search == 'tab' ? GlassTabSearch(active: false, onActiveChanged: (_) {}) : null,
  searchIcon: search == 'button' ? const SizedBox.square(dimension: 18) : null,
  onSearchTap: search == 'button' ? () {} : null,
  accessory: const SizedBox(key: _accessory, width: 40, height: 20),
);

void main() {
  for (final TextDirection direction in TextDirection.values) {
    for (final String search in <String>['none', 'button', 'tab']) {
      testWidgets('no glass lies on glass: ${direction.name}, search $search', (
        WidgetTester tester,
      ) async {
        for (final double width in <double>[320, 390, 800]) {
          for (int i = 0; i <= 50; i++) {
            final double progress = i / 50;
            await pumpKit(tester, _bar(progress, search), direction: direction, width: width);
            final List<Rect> glass = <Rect>[
              for (final Element e in find.byType(GlassSurface).evaluate())
                tester.getRect(find.byElementPredicate((Element other) => other == e)),
            ];
            expect(glass, hasLength(search == 'none' ? 2 : 3));
            for (int a = 0; a < glass.length; a++) {
              for (int b = a + 1; b < glass.length; b++) {
                final Rect both = glass[a].intersect(glass[b]);
                expect(
                  both.width > 0.01 && both.height > 0.01,
                  isFalse,
                  reason: 'at $progress, $width px: ${glass[a]} and ${glass[b]}',
                );
              }
            }
          }
        }
      });
    }

    testWidgets('open and minimized are as they were: ${direction.name}', (
      WidgetTester tester,
    ) async {
      Rect accessory() => tester.getRect(
        find.ancestor(of: find.byKey(_accessory), matching: find.byType(GlassSurface)),
      );
      await pumpKit(tester, _bar(0, 'button'), direction: direction, width: 390);
      expect(accessory().size, const Size(390, 48));
      expect(tester.getSize(find.byType(GlassTabBar)).height, 116);
      await pumpKit(tester, _bar(1, 'button'), direction: direction, width: 390);
      expect(accessory().size, const Size(390 - 140, 48));
      expect(accessory().left, 70);
      expect(tester.getSize(find.byType(GlassTabBar)).height, 60);
    });
  }
}
