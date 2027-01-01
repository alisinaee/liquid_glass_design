import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

void main() {
  testWidgets('an icon button is at least 44 px each way', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: GlassButton(
            variant: GlassButtonVariant.icon,
            semanticsLabel: 'Add',
            onPressed: () {},
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
    final Size size = tester.getSize(find.byType(GlassSurface));
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
  });

  testWidgets('a button is one node with one label', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    for (final VoidCallback? press in <VoidCallback?>[() {}, null]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: GlassButton(
              semanticsLabel: 'Copy the code',
              onPressed: press,
              child: const Text('Copy'),
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Copy the code'), findsOneWidget);
      expect(find.bySemanticsLabel('Copy'), findsNothing);
    }
    handle.dispose();
  });
}
