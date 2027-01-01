import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

Widget _all() => Column(
  children: <Widget>[
    GlassStepper(value: 1, onChanged: (_) {}, semanticsLabel: 'Copies'),
    GlassPageControl(count: 30, currentIndex: 3, onChanged: (_) {}),
    const GlassProgress.linear(value: 0.4),
    const GlassProgress.circular(value: 0.4),
    const GlassBadge(count: 120, child: SizedBox(width: 24, height: 24)),
    GlassChip(
      label: 'A chip with a very long label that cannot possibly fit on the line',
      onPressed: () {},
      onDeleted: () {},
    ),
    const GlassChip(label: 'Tag'),
  ],
);

void main() {
  for (final Brightness brightness in Brightness.values) {
    testWidgets('controls fit in ${brightness.name} at 320 px and text scale 2', (
      WidgetTester tester,
    ) async {
      await pumpKit(tester, _all(), brightness: brightness, width: 320, textScale: 2);
      expect(find.text('99+'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('stepper steps by tap and arrows within its bounds', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    double value = 1;
    await pumpKit(
      tester,
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => GlassStepper(
          value: value,
          max: 3,
          semanticsLabel: 'Copies',
          onChanged: (double v) => setState(() => value = v),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Copies'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Increase'));
    await tester.pump();
    expect(value, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    for (int i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
    }
    expect(value, 3);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(value, 2);
    semantics.dispose();
  });

  testWidgets('page control follows taps and arrows, mirrored right to left', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    final List<int> pages = <int>[];
    final FocusNode node = FocusNode();
    addTearDown(node.dispose);
    await pumpKit(
      tester,
      GlassPageControl(count: 5, currentIndex: 2, onChanged: pages.add, focusNode: node),
      direction: TextDirection.rtl,
    );
    expect(find.bySemanticsLabel('Page'), findsOneWidget);
    final Rect box = tester.getRect(find.byType(GlassPageControl));
    await tester.tapAt(box.centerLeft + const Offset(10, 0));
    node.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(pages, <int>[3, 1]);
    semantics.dispose();
  });

  testWidgets('progress only ticks while indeterminate', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await pumpKit(tester, const GlassProgress.linear(value: 0.45, semanticsLabel: 'Upload'));
    expect(tester.hasRunningAnimations, isFalse);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Upload')),
      matchesSemantics(label: 'Upload', value: '45%'),
    );
    await tester.pumpWidget(
      const Directionality(textDirection: TextDirection.ltr, child: GlassProgress.circular()),
    );
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Directionality(textDirection: TextDirection.ltr, child: GlassProgress.circular()),
      ),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    semantics.dispose();
  });

  testWidgets('badge is labelled and hidden at zero', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await pumpKit(
      tester,
      const Column(
        children: <Widget>[
          GlassBadge(count: 3, semanticsLabel: '3 unread'),
          GlassBadge(count: 0),
        ],
      ),
    );
    expect(find.bySemanticsLabel('3 unread'), findsOneWidget);
    expect(find.text('0'), findsNothing);
    semantics.dispose();
  });

  testWidgets('chip fires and is removed by button and key', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    int pressed = 0;
    int deleted = 0;
    await pumpKit(
      tester,
      GlassChip(label: 'Jazz', onPressed: () => pressed++, onDeleted: () => deleted++),
    );
    await tester.tap(find.text('Jazz'));
    await tester.tap(find.bySemanticsLabel('Remove Jazz'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    expect(<int>[pressed, deleted], <int>[2, 2]);
    semantics.dispose();
  });
}
