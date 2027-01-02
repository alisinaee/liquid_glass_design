import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

void main() {
  late List<String> log;

  Widget row({VoidCallback? onTap, bool full = true}) {
    log = <String>[];
    return SizedBox(
      width: 360,
      child: GlassSwipeActions(
        allowsFullSwipe: full,
        leading: <GlassSwipeAction>[
          GlassSwipeAction(label: 'Pin', onPressed: () => log.add('pin')),
        ],
        trailing: <GlassSwipeAction>[
          GlassSwipeAction(label: 'Delete', destructive: true, onPressed: () => log.add('delete')),
          GlassSwipeAction(label: 'More', onPressed: () => log.add('more')),
        ],
        child: GlassListTile(title: 'Mail', onTap: onTap),
      ),
    );
  }

  testWidgets('a swipe opens a side, and its button runs and closes', (WidgetTester tester) async {
    for (final TextDirection direction in TextDirection.values) {
      final double end = direction == TextDirection.ltr ? -1 : 1;
      await pumpKit(tester, Center(child: row()), direction: direction);
      await tester.drag(find.text('Mail'), Offset(130 * end, 0));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Pin'), findsNothing);
      // The first action lies at the edge.
      expect(
        (tester.getCenter(find.text('Delete')).dx - tester.getCenter(find.text('More')).dx) * end,
        lessThan(0),
      );
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(log, <String>['more']);
      expect(find.text('Delete'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a long swipe runs the first action, unless not allowed', (
    WidgetTester tester,
  ) async {
    await pumpKit(tester, Center(child: row()));
    await tester.drag(find.text('Mail'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(log, <String>['delete']);
    await pumpKit(tester, Center(child: row(full: false)));
    await tester.drag(find.text('Mail'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(log, isEmpty);
    expect(find.text('More'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('More'), findsNothing);
  });

  testWidgets('arrows bring out a side, Enter runs, Escape closes, Delete deletes', (
    WidgetTester tester,
  ) async {
    for (final VoidCallback? onTap in <VoidCallback?>[() {}, null]) {
      await pumpKit(tester, Center(child: row(onTap: onTap)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('Pin'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(log, <String>['pin']);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text('More'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('More'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();
      expect(log, <String>['pin', 'delete']);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('screen readers get the actions on the row', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpKit(tester, Center(child: row(onTap: () {})));
    final SemanticsNode node = tester.getSemantics(find.text('Mail'));
    final List<String?> names = <String?>[
      for (final int id in node.getSemanticsData().customSemanticsActionIds!)
        CustomSemanticsAction.getAction(id)!.label,
    ];
    expect(names, unorderedEquals(<String>['Pin', 'Delete', 'More']));
    handle.dispose();
  });

  testWidgets('large text does not overflow an open row', (WidgetTester tester) async {
    await pumpKit(tester, Center(child: row()), textScale: 3);
    await tester.drag(find.text('Mail'), const Offset(-140, 0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
