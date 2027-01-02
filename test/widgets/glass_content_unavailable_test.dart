import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

void main() {
  testWidgets('it shows a header, a description and working actions', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    int retried = 0;
    await pumpKit(
      tester,
      GlassContentUnavailable(
        icon: const SizedBox.square(dimension: 40),
        title: 'No connection',
        description: 'Check your network.',
        actions: <Widget>[GlassButton(onPressed: () => retried++, child: const Text('Retry'))],
      ),
    );
    expect(tester.getSemantics(find.text('No connection')), isSemantics(isHeader: true));
    await tester.tap(find.text('Retry'));
    expect(retried, 1);
    handle.dispose();
  });

  testWidgets('it scrolls instead of overflowing', (WidgetTester tester) async {
    await pumpKit(
      tester,
      const SizedBox(
        width: 200,
        height: 120,
        child: GlassContentUnavailable(
          title: 'No results for this long search',
          description: 'Try another word.',
        ),
      ),
      textScale: 3,
    );
    expect(tester.takeException(), isNull);
  });
}
