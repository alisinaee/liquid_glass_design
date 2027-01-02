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

  // The painted capsule behind the label.
  Rect capsule(WidgetTester tester, String label) => tester.getRect(
    find
        .ancestor(
          of: find.text(label),
          matching: find.byWidgetPredicate(
            (Widget w) =>
                w is DecoratedBox &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).color != null,
          ),
        )
        .first,
  );

  testWidgets('capsules lie inside the row with a gap and grow as they are revealed', (
    WidgetTester tester,
  ) async {
    for (final TextDirection direction in TextDirection.values) {
      final double end = direction == TextDirection.ltr ? -1 : 1;
      await pumpKit(tester, Center(child: row(full: false)), direction: direction);
      final Rect bounds = tester.getRect(find.byType(GlassSwipeActions));
      final TestGesture finger = await tester.startGesture(bounds.center);
      await finger.moveBy(Offset(30 * end, 0));
      await finger.moveBy(Offset(60 * end, 0));
      await tester.pump();
      final double partly = capsule(tester, 'Delete').width;
      await finger.moveBy(Offset(100 * end, 0));
      await finger.up();
      await tester.pumpAndSettle();
      final Rect delete = capsule(tester, 'Delete');
      final Rect more = capsule(tester, 'More');
      expect(partly, lessThan(delete.width));
      expect(delete.top - bounds.top, 4);
      expect(bounds.bottom - delete.bottom, 4);
      expect(
        direction == TextDirection.ltr ? bounds.right - delete.right : delete.left - bounds.left,
        6,
      );
      expect(
        direction == TextDirection.ltr ? delete.left - more.right : more.left - delete.right,
        6,
      );
      // The touch target is the whole height of the row.
      expect(tester.getSize(find.bySemanticsLabel('Delete')).height, greaterThanOrEqualTo(44));
      expect(tester.getSize(find.bySemanticsLabel('Delete')).width, greaterThanOrEqualTo(44));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a full swipe stretches the first action over the row, then closes', (
    WidgetTester tester,
  ) async {
    await pumpKit(tester, Center(child: row()));
    final Rect bounds = tester.getRect(find.byType(GlassSwipeActions));
    final TestGesture finger = await tester.startGesture(bounds.center);
    await finger.moveBy(const Offset(-30, 0));
    await finger.moveBy(const Offset(-230, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final double stretching = capsule(tester, 'Delete').width;
    await tester.pump(const Duration(seconds: 1));
    // It fills what is revealed.
    expect(capsule(tester, 'Delete').width, greaterThan(stretching));
    expect(capsule(tester, 'Delete').width, closeTo(260 - 12, 2));
    await finger.up();
    expect(log, <String>['delete']);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(capsule(tester, 'Delete').width, greaterThan(300));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);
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
