import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

Widget _launcher(void Function(BuildContext context) open) => Builder(
  builder: (BuildContext context) =>
      GlassButton(onPressed: () => open(context), child: const Text('Open')),
);

void main() {
  for (final Brightness brightness in Brightness.values) {
    testWidgets('overlays fit in ${brightness.name} at 320 px and text scale 2', (
      WidgetTester tester,
    ) async {
      await pumpKit(
        tester,
        Column(
          children: <Widget>[
            GlassMenuButton(
              semanticsLabel: 'More',
              items: <GlassMenuItem>[
                GlassMenuItem(label: 'A rather long menu entry', onSelected: () {}),
              ],
              child: const Text('More'),
            ),
            _launcher(
              (BuildContext context) => showGlassAlert<void>(
                context: context,
                title: 'Delete the whole library?',
                message: 'This cannot be undone.',
                actions: const <GlassAlertAction<void>>[
                  GlassAlertAction<void>(label: 'Cancel', role: GlassActionRole.cancel),
                  GlassAlertAction<void>(label: 'Delete', role: GlassActionRole.destructive),
                ],
              ),
            ),
          ],
        ),
        brightness: brightness,
        width: 320,
        textScale: 2,
      );
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(find.byType(GlassContextMenu), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('This cannot be undone.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('menu button works by keyboard, closes and returns focus', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    final FocusNode node = FocusNode();
    addTearDown(node.dispose);
    int copies = 0;
    await pumpKit(
      tester,
      GlassMenuButton(
        semanticsLabel: 'More',
        focusNode: node,
        items: <GlassMenuItem>[GlassMenuItem(label: 'Copy', onSelected: () => copies++)],
        child: const Text('...'),
      ),
    );
    expect(find.bySemanticsLabel('More'), findsOneWidget);
    node.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(copies, 1);
    expect(find.text('Copy'), findsNothing);
    expect(node.hasFocus, isTrue);
    semantics.dispose();
  });

  testWidgets('alert returns the default on Enter and cancel on Escape', (
    WidgetTester tester,
  ) async {
    final List<String?> results = <String?>[];
    await pumpKit(
      tester,
      _launcher((BuildContext context) async {
        results.add(
          await showGlassAlert<String>(
            context: context,
            title: 'Save?',
            actions: const <GlassAlertAction<String>>[
              GlassAlertAction<String>(label: 'No', value: 'no', role: GlassActionRole.cancel),
              GlassAlertAction<String>(label: 'Yes', value: 'yes', isDefault: true),
            ],
          ),
        );
      }),
    );
    for (final LogicalKeyboardKey key in <LogicalKeyboardKey>[
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.escape,
    ]) {
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }
    expect(results, <String?>['yes', 'no']);
  });

  testWidgets('action sheet adds a cancel action and fires a choice', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    int shared = 0;
    await pumpKit(
      tester,
      _launcher(
        (BuildContext context) => showGlassActionSheet<void>(
          context: context,
          actions: <GlassAlertAction<void>>[
            GlassAlertAction<void>(label: 'Share', onPressed: () => shared++),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Cancel'), findsOneWidget);
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(shared, 1);
    expect(find.text('Cancel'), findsNothing);
    semantics.dispose();
  });

  testWidgets('toast fires its action, closes on Escape and by time', (WidgetTester tester) async {
    int undone = 0;
    await pumpKit(
      tester,
      _launcher(
        (BuildContext context) => showGlassToast(
          context: context,
          message: 'Moved to the bin, with a long explanation',
          actionLabel: 'Undo',
          onAction: () => undone++,
        ),
      ),
      width: 320,
      textScale: 2,
    );
    Future<void> show() async {
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    await show();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    await show();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text('Undo'), findsNothing);
    await show();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
