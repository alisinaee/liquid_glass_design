import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

// A framed part of the screen with a navigator of its own, inside a scene.
Future<BuildContext> framed(WidgetTester tester) async {
  late BuildContext inside;
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      builder: (BuildContext context, _) => Navigator(
        onGenerateRoute: (_) => PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => Center(
            child: SizedBox(
              width: 500,
              height: 500,
              child: GlassScene(
                background: const ColoredBox(color: Color(0xFF204060)),
                child: Navigator(
                  onGenerateRoute: (_) => PageRouteBuilder<void>(
                    pageBuilder: (BuildContext context, _, _) {
                      inside = context;
                      return const SizedBox.expand();
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return inside;
}

bool inScene(WidgetTester tester, Type panel) =>
    GlassScene.maybeOf(tester.element(find.byType(panel))) != null;

void main() {
  final Map<String, (Type, void Function(BuildContext, bool))> overlays =
      <String, (Type, void Function(BuildContext, bool))>{
        'alert': (
          GlassAlert<int>,
          (BuildContext c, bool root) => showGlassAlert<int>(
            context: c,
            title: 'Sure?',
            actions: const <GlassAlertAction<int>>[GlassAlertAction<int>(label: 'Yes')],
            useRootNavigator: root,
          ),
        ),
        'action sheet': (
          GlassAlert<int>,
          (BuildContext c, bool root) => showGlassActionSheet<int>(
            context: c,
            actions: const <GlassAlertAction<int>>[GlassAlertAction<int>(label: 'Yes')],
            useRootNavigator: root,
          ),
        ),
        'popover': (
          GlassPopover,
          (BuildContext c, bool root) => showGlassPopover<void>(
            context: c,
            builder: (_) => const Text('Facts'),
            useRootNavigator: root,
          ),
        ),
        'sheet': (
          GlassSheet,
          (BuildContext c, bool root) => showGlassSheet<void>(
            context: c,
            builder: (_) => const Text('Sheet'),
            useRootNavigator: root,
          ),
        ),
        'toast': (
          GlassToast,
          (BuildContext c, bool root) =>
              showGlassToast(context: c, message: 'Done', useRootNavigator: root),
        ),
      };

  overlays.forEach((String name, (Type, void Function(BuildContext, bool)) overlay) {
    final (Type panel, void Function(BuildContext, bool) show) = overlay;
    for (final bool root in <bool>[true, false]) {
      testWidgets('$name, useRootNavigator $root', (WidgetTester tester) async {
        show(await framed(tester), root);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(inScene(tester, panel), !root);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 10));
      });
    }
  });

  testWidgets('typed text has the family of the text around it', (WidgetTester tester) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (_, _) => const DefaultTextStyle(
          style: TextStyle(fontFamily: 'Mine'),
          child: Center(
            child: SizedBox(width: 300, child: GlassTextField(placeholder: 'Name')),
          ),
        ),
      ),
    );
    expect(tester.widget<EditableText>(find.byType(EditableText)).style.fontFamily, 'Mine');
  });

  testWidgets('escape goes past a search bar with nothing to clear', (WidgetTester tester) async {
    int escaped = 0;
    final TextEditingController text = TextEditingController(text: 'tea');
    addTearDown(text.dispose);
    final FocusNode node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (BuildContext context, _, _) => builder(context),
        ),
        home: CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.escape): () => escaped++,
          },
          child: Center(
            child: SizedBox(
              width: 300,
              child: GlassSearchBar(controller: text, focusNode: node, autofocus: true),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect((text.text, escaped, node.hasFocus), ('', 0, true));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect((escaped, node.hasFocus), (1, false));
  });
}
