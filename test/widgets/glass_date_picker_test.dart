import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

void main() {
  late List<DateTime> log;

  Widget picker({
    GlassDatePickerMode mode = GlassDatePickerMode.date,
    GlassDatePickerStyle style = GlassDatePickerStyle.graphical,
    DateTime? min,
    DateTime? max,
    int firstDayOfWeek = DateTime.monday,
  }) {
    DateTime value = DateTime(2027, 1, 15, 9, 30);
    log = <DateTime>[];
    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) => SizedBox(
        width: 340,
        child: GlassDatePicker(
          value: value,
          mode: mode,
          style: style,
          min: min,
          max: max,
          firstDayOfWeek: firstDayOfWeek,
          onChanged: (DateTime next) {
            log.add(next);
            setState(() => value = next);
          },
        ),
      ),
    );
  }

  testWidgets('a day is chosen, keeping the time, and months are paged', (
    WidgetTester tester,
  ) async {
    await pumpKit(tester, Center(child: picker()));
    expect(find.text('January 2027'), findsOneWidget);
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(log, <DateTime>[DateTime(2027, 1, 20, 9, 30)]);
    await tester.tap(find.bySemanticsLabel('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('February 2027'), findsOneWidget);
    expect(find.text('29'), findsNothing);
  });

  testWidgets('days and months outside min and max cannot be reached', (WidgetTester tester) async {
    await pumpKit(
      tester,
      Center(
        child: picker(min: DateTime(2027, 1, 10), max: DateTime(2027, 1, 25, 23)),
      ),
    );
    await tester.tap(find.text('5'));
    await tester.tap(find.text('28'));
    await tester.tap(find.bySemanticsLabel('Next month'));
    await tester.tap(find.bySemanticsLabel('Previous month'));
    await tester.pumpAndSettle();
    expect(log, isEmpty);
    expect(find.text('January 2027'), findsOneWidget);
  });

  testWidgets('arrows move by days and weeks, across months, mirrored right to left', (
    WidgetTester tester,
  ) async {
    for (final TextDirection direction in TextDirection.values) {
      await pumpKit(tester, Center(child: picker()), direction: direction);
      // The two month buttons come first.
      for (int i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(log.last.day, direction == TextDirection.ltr ? 16 : 14);
      for (int i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
      }
      expect(find.text('February 2027'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the week starts on the asked day', (WidgetTester tester) async {
    await pumpKit(tester, Center(child: picker(firstDayOfWeek: DateTime.sunday)));
    expect(tester.getCenter(find.text('Su')).dx, lessThan(tester.getCenter(find.text('Mo')).dx));
    // January 3rd 2027 is a Sunday.
    expect(tester.getCenter(find.text('3')).dx, tester.getCenter(find.text('Su')).dx);
  });

  testWidgets('time wheels change hour and period, within max', (WidgetTester tester) async {
    await pumpKit(
      tester,
      Center(
        child: picker(mode: GlassDatePickerMode.time, max: DateTime(2027, 1, 15, 20)),
      ),
    );
    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    expect(log.last, DateTime(2027, 1, 15, 10, 30));
    await tester.tap(find.text('PM'));
    await tester.pumpAndSettle();
    expect(log.last, DateTime(2027, 1, 15, 20));
  });

  testWidgets('the compact buttons open a popover that follows the choice', (
    WidgetTester tester,
  ) async {
    await pumpKit(
      tester,
      Center(
        child: picker(mode: GlassDatePickerMode.dateAndTime, style: GlassDatePickerStyle.compact),
      ),
    );
    expect(find.text('9:30 AM'), findsOneWidget);
    await tester.tap(find.text('Jan 15, 2027'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(find.text('Jan 20, 2027'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('January 2027'), findsNothing);
  });

  testWidgets('large text on a narrow screen does not overflow', (WidgetTester tester) async {
    await pumpKit(
      tester,
      Center(
        child: SingleChildScrollView(child: picker(mode: GlassDatePickerMode.dateAndTime)),
      ),
      textScale: 2.5,
      width: 320,
    );
    expect(tester.takeException(), isNull);
  });
}
