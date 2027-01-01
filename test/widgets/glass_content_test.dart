import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

void main() {
  for (final Brightness brightness in Brightness.values) {
    testWidgets('content fits in ${brightness.name} at 320 px and text scale 2', (
      WidgetTester tester,
    ) async {
      await pumpKit(
        tester,
        SingleChildScrollView(
          child: Column(
            children: <Widget>[
              const GlassTextField(
                placeholder: 'A long placeholder that does not fit',
                errorText: 'This is not a valid address, please try again',
              ),
              const GlassCard(child: Text('A card with quite a lot of text inside it')),
              GlassListSection(
                header: 'Settings',
                footer: 'Some longer explanation of what these settings do.',
                children: <Widget>[
                  GlassListTile(
                    title: 'Language and region',
                    subtitle: 'For the whole application',
                    trailing: const Text('English (United Kingdom)'),
                    showChevron: true,
                    onTap: () {},
                  ),
                  const GlassListTile(title: 'Version', trailing: Text('1.0')),
                ],
              ),
            ],
          ),
        ),
        brightness: brightness,
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('text field edits, submits and is labelled', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    String? submitted;
    await pumpKit(
      tester,
      GlassTextField(placeholder: 'Name', onSubmitted: (String v) => submitted = v),
    );
    expect(find.bySemanticsLabel(RegExp('Name')), findsWidgets);
    await tester.tap(find.byType(GlassTextField));
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'Ada');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(submitted, 'Ada');
    semantics.dispose();
  });

  testWidgets('card and tile are buttons for tap, keyboard and screen readers', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    int card = 0;
    int tile = 0;
    await pumpKit(
      tester,
      Column(
        children: <Widget>[
          GlassCard(onPressed: () => card++, semanticsLabel: 'Open album', child: const Text('A')),
          GlassListSection(
            children: <Widget>[GlassListTile(title: 'Sound', onTap: () => tile++)],
          ),
        ],
      ),
    );
    expect(find.bySemanticsLabel('Open album'), findsOneWidget);
    await tester.tap(find.text('A'));
    await tester.tap(find.text('Sound'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(<int>[card, tile], <int>[2, 1]);
    semantics.dispose();
  });
}
