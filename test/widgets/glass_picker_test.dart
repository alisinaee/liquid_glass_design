import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

const Map<int, String> _options = <int, String>{0: 'Small', 1: 'Medium', 2: 'Large'};

void main() {
  Widget picker(GlassPickerStyle style, List<int> log) {
    int value = 1;
    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) => SizedBox(
        width: 240,
        child: GlassPicker<int>(
          options: _options,
          value: value,
          semanticsLabel: 'Size',
          style: style,
          onChanged: (int next) {
            log.add(next);
            setState(() => value = next);
          },
        ),
      ),
    );
  }

  testWidgets('the menu shows the value, marks it and reports a choice', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final List<int> log = <int>[];
    await pumpKit(tester, Center(child: picker(GlassPickerStyle.menu, log)));
    expect(tester.getSize(find.byType(GlassPicker<int>)).height, greaterThanOrEqualTo(44));
    expect(find.bySemanticsLabel('Size'), findsOneWidget);
    await tester.tap(find.text('Medium'));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(find.bySemanticsLabel('Medium')), isSemantics(isSelected: true));
    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();
    expect(log, <int>[2]);
    expect(find.text('Small'), findsNothing);
    expect(find.text('Large'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the menu works with the keyboard and Escape closes it', (WidgetTester tester) async {
    final List<int> log = <int>[];
    await pumpKit(tester, Center(child: picker(GlassPickerStyle.menu, log)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(log, <int>[2]);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Small'), findsNothing);
  });

  testWidgets('the wheel turns by drag, tap and keys, and reports each choice once', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final List<int> log = <int>[];
    await pumpKit(tester, Center(child: picker(GlassPickerStyle.wheel, log)));
    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();
    expect(log, <int>[2]);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(log, <int>[2, 0]);
    await tester.drag(find.byType(ListWheelScrollView), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(log, <int>[2, 0, 1]);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Size')),
      isSemantics(value: 'Medium', increasedValue: 'Large', decreasedValue: 'Small'),
    );
    handle.dispose();
  });

  testWidgets('large text, right to left and reduced motion', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    for (final GlassPickerStyle style in GlassPickerStyle.values) {
      await pumpKit(
        tester,
        Center(child: picker(style, <int>[])),
        textScale: 3,
        direction: TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
