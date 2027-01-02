import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

void main() {
  testWidgets('it takes several lines, grows, and a tap anywhere starts typing', (
    WidgetTester tester,
  ) async {
    final TextEditingController text = TextEditingController();
    final FocusNode node = FocusNode();
    addTearDown(text.dispose);
    addTearDown(node.dispose);
    await pumpKit(
      tester,
      Center(
        child: SizedBox(
          width: 300,
          child: GlassTextEditor(
            controller: text,
            focusNode: node,
            placeholder: 'Notes',
            minLines: 3,
            maxLines: 5,
          ),
        ),
      ),
    );
    final double empty = tester.getSize(find.byType(GlassTextEditor)).height;
    expect(empty, greaterThan(80));
    await tester.tapAt(tester.getBottomLeft(find.byType(GlassTextEditor)) + const Offset(40, -14));
    await tester.pump();
    expect(node.hasFocus, isTrue);
    await tester.enterText(find.byType(EditableText), 'a\nb\nc\nd\ne\nf\ng');
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(GlassTextEditor)).height, greaterThan(empty));
    expect(tester.widget<EditableText>(find.byType(EditableText)).maxLines, 5);
  });

  testWidgets('an error is shown, and large text does not overflow', (WidgetTester tester) async {
    await pumpKit(
      tester,
      const Center(
        child: SizedBox(
          width: 300,
          child: GlassTextEditor(placeholder: 'Notes', errorText: 'Too short'),
        ),
      ),
      textScale: 2,
      direction: TextDirection.rtl,
    );
    expect(find.text('Too short'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
