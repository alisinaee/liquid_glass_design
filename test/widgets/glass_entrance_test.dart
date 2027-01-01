import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

Widget _app(bool still, void Function(BuildContext context) open) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (BuildContext context, _, _) => builder(context),
  ),
  builder: (BuildContext context, Widget? child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: still),
    child: child!,
  ),
  home: Builder(
    builder: (BuildContext context) => Align(
      alignment: Alignment.centerLeft,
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
    'an action sheet': (BuildContext context) => showGlassActionSheet<void>(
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

  GlassSurface panel(WidgetTester tester) => tester.widget<GlassSurface>(
    find.ancestor(of: find.text('Word'), matching: find.byType(GlassSurface)),
  );

  // No layer that fades may hold the glass.
  void expectUnfaded(WidgetTester tester) {
    final Finder fades = find.ancestor(
      of: find.ancestor(of: find.text('Word'), matching: find.byType(GlassSurface)),
      matching: find.byType(FadeTransition),
    );
    for (final FadeTransition fade in tester.widgetList<FadeTransition>(fades)) {
      expect(fade.opacity.value, 1);
    }
  }

  for (final MapEntry<String, void Function(BuildContext)> overlay in overlays.entries) {
    testWidgets('${overlay.key} appears by its glass', (WidgetTester tester) async {
      await tester.pumpWidget(_app(false, overlay.value));
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(panel(tester).presence, inExclusiveRange(0, 1));
      expectUnfaded(tester);
      await tester.pump(const Duration(milliseconds: 400));
      expect(panel(tester).presence, 1);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('${overlay.key} does not move with animations off', (WidgetTester tester) async {
      await tester.pumpWidget(_app(true, overlay.value));
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump();
      final Offset at = tester.getTopLeft(find.text('Word'));
      expect(panel(tester).presence, 1);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(find.text('Word')), at);
      await tester.pump(const Duration(seconds: 4));
    });
  }

  testWidgets('a menu appears by its glass', (WidgetTester tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(800, 600)),
          child: Navigator(
            onGenerateRoute: (RouteSettings settings) => PageRouteBuilder<void>(
              pageBuilder: (BuildContext context, _, _) => Center(
                child: GlassMenuButton(
                  semanticsLabel: 'More',
                  items: <GlassMenuItem>[GlassMenuItem(label: 'Word', onSelected: () {})],
                  child: const Text('More'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('More'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(panel(tester).presence, inExclusiveRange(0, 1));
    expectUnfaded(tester);
  });
}
