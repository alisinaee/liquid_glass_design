import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget child) =>
      tester.pumpWidget(MaterialApp(home: Center(child: child)));

  testWidgets('an alert panel in a layout reports the choice and closes nothing', (
    WidgetTester tester,
  ) async {
    final List<String> chosen = <String>[];
    await show(
      tester,
      GlassAlert<void>(
        title: 'Delete photo?',
        actions: <GlassAlertAction<void>>[
          const GlassAlertAction<void>(label: 'Cancel', role: GlassActionRole.cancel),
          GlassAlertAction<void>(label: 'Delete', onPressed: () => chosen.add('pressed')),
        ],
        onSelected: (GlassAlertAction<void>? action) => chosen.add(action!.label),
      ),
    );
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(chosen, <String>['Delete', 'pressed']);
    expect(find.text('Delete photo?'), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.context?.widget, isNot(isA<Text>()));
  });

  testWidgets('a stacked alert puts two buttons under each other', (WidgetTester tester) async {
    for (final bool stacked in <bool>[false, true]) {
      await show(
        tester,
        GlassAlert<void>(
          stacked: stacked,
          actions: const <GlassAlertAction<void>>[
            GlassAlertAction<void>(label: 'One'),
            GlassAlertAction<void>(label: 'Two'),
          ],
        ),
      );
      final double drop =
          tester.getCenter(find.text('Two')).dy - tester.getCenter(find.text('One')).dy;
      expect(drop, stacked ? greaterThan(40) : 0);
    }
  });

  testWidgets('a toast panel calls its action', (WidgetTester tester) async {
    int undone = 0;
    await show(tester, GlassToast(message: 'Moved', actionLabel: 'Undo', onAction: () => undone++));
    await tester.tap(find.text('Undo'));
    expect(undone, 1);
  });

  testWidgets('a sheet panel shows its grabber above the content only when asked', (
    WidgetTester tester,
  ) async {
    for (final bool grabber in <bool>[true, false]) {
      await show(tester, GlassSheet(showGrabber: grabber, child: const Text('Body')));
      expect(
        find.descendant(of: find.byType(GlassSheet), matching: find.byType(Column)),
        grabber ? findsOneWidget : findsNothing,
      );
    }
  });
}
