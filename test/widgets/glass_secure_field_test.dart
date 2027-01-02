import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

void main() {
  bool hidden(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).obscureText;

  testWidgets('the button shows and hides, by touch and keyboard', (WidgetTester tester) async {
    await pumpKit(
      tester,
      const Center(
        child: SizedBox(width: 300, child: GlassSecureField(placeholder: 'Password')),
      ),
    );
    expect(hidden(tester), isTrue);
    expect(tester.getSize(find.byType(GlassSecureField)).height, lessThan(52));
    final Finder show = find.bySemanticsLabel('Show password');
    expect(tester.getSize(show).shortestSide, greaterThanOrEqualTo(44));
    await tester.tap(show);
    await tester.pump();
    expect(hidden(tester), isFalse);
    await tester.tap(find.bySemanticsLabel('Hide password'));
    await tester.pump();
    expect(hidden(tester), isTrue);
    await tester.tap(find.byType(EditableText));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(hidden(tester), isFalse);
  });

  testWidgets('without the button there is none', (WidgetTester tester) async {
    await pumpKit(
      tester,
      const Center(child: SizedBox(width: 300, child: GlassSecureField(revealable: false))),
      textScale: 2.5,
    );
    expect(find.bySemanticsLabel('Show password'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
