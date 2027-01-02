import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

void main() {
  const Widget group = SizedBox(
    width: 300,
    child: GlassDisclosureGroup(title: 'Details', children: <Widget>[Text('Hidden')]),
  );

  testWidgets('it opens on a spring, closes, and says which it is', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpKit(tester, const Center(child: group));
    expect(find.text('Hidden'), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Details')),
      isSemantics(hasExpandedState: true, isExpanded: false, isButton: true),
    );
    final double closed = tester.getSize(find.byType(GlassDisclosureGroup)).height;
    await tester.tap(find.text('Details'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final double moving = tester.getSize(find.byType(GlassDisclosureGroup)).height;
    await tester.pumpAndSettle();
    final double open = tester.getSize(find.byType(GlassDisclosureGroup)).height;
    expect(moving, allOf(greaterThan(closed), lessThan(open)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Hidden'), findsNothing);
    handle.dispose();
  });

  testWidgets('with reduced motion it just opens', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpKit(tester, const Center(child: group), direction: TextDirection.rtl, textScale: 2);
    await tester.tap(find.text('Details'));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Hidden'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a controlled group asks and waits', (WidgetTester tester) async {
    final List<bool> asked = <bool>[];
    Widget controlled(bool open) => Center(
      child: SizedBox(
        width: 300,
        child: GlassDisclosureGroup(
          title: 'Details',
          expanded: open,
          onExpansionChanged: asked.add,
          children: const <Widget>[Text('Hidden')],
        ),
      ),
    );
    await pumpKit(tester, controlled(false));
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(asked, <bool>[true]);
    expect(find.text('Hidden'), findsNothing);
    await pumpKit(tester, controlled(true));
    expect(find.text('Hidden'), findsOneWidget);
  });
}
