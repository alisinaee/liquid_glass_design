import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

void main() {
  late double value;
  late FocusNode node;

  Future<void> show(
    WidgetTester tester, {
    TextDirection direction = TextDirection.ltr,
    int? divisions,
    bool enabled = true,
  }) {
    value = 0.5;
    node = FocusNode();
    addTearDown(node.dispose);
    return tester.pumpWidget(
      Directionality(
        textDirection: direction,
        child: Center(
          child: SizedBox(
            width: 224,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter set) => GlassSlider(
                value: value,
                divisions: divisions,
                focusNode: node,
                semanticsLabel: 'Volume',
                onChanged: enabled ? (double v) => set(() => value = v) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<double> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
    return value;
  }

  testWidgets('keys move it by 5 % and to the ends', (WidgetTester tester) async {
    await show(tester);
    node.requestFocus();
    await tester.pump();
    expect(await press(tester, LogicalKeyboardKey.arrowRight), closeTo(0.55, 1e-9));
    expect(await press(tester, LogicalKeyboardKey.arrowLeft), closeTo(0.5, 1e-9));
    expect(await press(tester, LogicalKeyboardKey.arrowUp), closeTo(0.55, 1e-9));
    expect(await press(tester, LogicalKeyboardKey.arrowDown), closeTo(0.5, 1e-9));
    expect(await press(tester, LogicalKeyboardKey.home), 0);
    expect(await press(tester, LogicalKeyboardKey.end), 1);
  });

  testWidgets('keys move it by one division', (WidgetTester tester) async {
    await show(tester, divisions: 4);
    node.requestFocus();
    await tester.pump();
    expect(await press(tester, LogicalKeyboardKey.arrowRight), 0.75);
  });

  testWidgets('right to left mirrors the keys and the track', (WidgetTester tester) async {
    await show(tester, direction: TextDirection.rtl);
    node.requestFocus();
    await tester.pump();
    expect(await press(tester, LogicalKeyboardKey.arrowLeft), closeTo(0.55, 1e-9));
    expect(await press(tester, LogicalKeyboardKey.arrowRight), closeTo(0.5, 1e-9));
    final Rect track = tester.getRect(find.byType(GlassSlider));
    await tester.tapAt(Offset(track.left + 1, track.center.dy));
    await tester.pumpAndSettle();
    expect(value, 1);
  });

  testWidgets('a ring shows keyboard focus', (WidgetTester tester) async {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
    final Finder ring = find.byWidgetPredicate(
      (Widget w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).shape == BoxShape.circle &&
          (w.decoration as BoxDecoration).border != null,
    );
    await show(tester);
    final int before = ring.evaluate().length;
    node.requestFocus();
    await tester.pumpAndSettle();
    expect(ring.evaluate().length, before + 1);
  });

  testWidgets('screen readers read and move it', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await show(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Volume')),
      matchesSemantics(
        label: 'Volume',
        value: '0.50',
        increasedValue: '0.55',
        decreasedValue: '0.45',
        textDirection: TextDirection.ltr,
        isSlider: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    final int id = tester.getSemantics(find.bySemanticsLabel('Volume')).id;
    tester.binding.pipelineOwner.semanticsOwner?.performAction(id, SemanticsAction.increase);
    await tester.pump();
    expect(value, closeTo(0.55, 1e-9));
    handle.dispose();
  });

  testWidgets('without onChanged it takes no focus and has no actions', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await show(tester, enabled: false);
    node.requestFocus();
    await tester.pump();
    expect(node.hasFocus, isFalse);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Volume')),
      matchesSemantics(
        label: 'Volume',
        value: '0.50',
        textDirection: TextDirection.ltr,
        isSlider: true,
        hasEnabledState: true,
      ),
    );
    handle.dispose();
  });
}
