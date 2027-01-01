import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

// An app without Material, where Flutter underlines text that has no style.
Widget _app(void Function(BuildContext context) open) => WidgetsApp(
  color: const Color(0xFF000000),
  textStyle: const TextStyle(decoration: TextDecoration.underline),
  pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (BuildContext context, _, _) => builder(context),
  ),
  home: Builder(
    builder: (BuildContext context) => Center(
      child: GlassButton(onPressed: () => open(context), child: const Text('Open')),
    ),
  ),
);

void main() {
  final Map<String, void Function(BuildContext)> overlays = <String, void Function(BuildContext)>{
    'an alert': (BuildContext context) => showGlassAlert<void>(
      context: context,
      title: 'Word',
      actions: const <GlassAlertAction<void>>[GlassAlertAction<void>(label: 'OK')],
    ),
    'a sheet': (BuildContext context) => showGlassSheet<void>(
      context: context,
      builder: (BuildContext context) => const Text('Word'),
    ),
    'a toast': (BuildContext context) => showGlassToast(context: context, message: 'Word'),
  };
  for (final MapEntry<String, void Function(BuildContext)> overlay in overlays.entries) {
    testWidgets('the text of ${overlay.key} is not underlined', (WidgetTester tester) async {
      await tester.pumpWidget(_app(overlay.value));
      await tester.tap(find.text('Open'));
      await tester.pump(const Duration(milliseconds: 400));
      final RichText text = tester.widget(
        find.descendant(of: find.text('Word'), matching: find.byType(RichText)),
      );
      expect(text.text.style!.decoration, TextDecoration.none);
      await tester.pump(const Duration(seconds: 4));
    });
  }
}
