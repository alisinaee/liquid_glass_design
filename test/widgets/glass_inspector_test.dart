import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

class _Demo extends StatefulWidget {
  const _Demo();

  @override
  State<_Demo> createState() => _DemoState();
}

class _DemoState extends State<_Demo> {
  bool shown = false;

  @override
  Widget build(BuildContext context) => GlassInspector(
    isPresented: shown,
    onDismiss: () => setState(() => shown = false),
    inspector: const Text('Details'),
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: GlassButton(onPressed: () => setState(() => shown = true), child: const Text('Info')),
    ),
  );
}

void main() {
  testWidgets('wide: a column at the end that the content makes room for', (
    WidgetTester tester,
  ) async {
    for (final TextDirection direction in TextDirection.values) {
      await pumpKit(tester, const _Demo(), width: 900, direction: direction);
      expect(find.text('Details'), findsNothing);
      await tester.tap(find.text('Info'));
      await tester.pumpAndSettle();
      final double x = tester.getCenter(find.text('Details')).dx;
      expect(x, direction == TextDirection.ltr ? greaterThan(560) : lessThan(340));
      expect(find.bySemanticsLabel('Close inspector'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('narrow: a sheet that Escape and a tap beside it close', (WidgetTester tester) async {
    await pumpKit(tester, const _Demo(), width: 400);
    await tester.tap(find.text('Info'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('Details')).dy, greaterThan(400));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsNothing);
    await tester.tap(find.text('Info'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsNothing);
  });

  testWidgets('with reduced motion it is just there', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpKit(tester, const _Demo(), width: 400, textScale: 2);
    await tester.tap(find.text('Info'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Details'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
