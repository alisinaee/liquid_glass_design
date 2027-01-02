import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

const Widget _dot = SizedBox(width: 18, height: 18);

void main() {
  testWidgets('slider has labels, ticks and a neutral value, with or without thumb', (
    WidgetTester tester,
  ) async {
    for (final TextDirection direction in TextDirection.values) {
      for (final bool thumb in <bool>[true, false]) {
        double value = 0.2;
        await pumpKit(
          tester,
          SizedBox(
            width: 300,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter set) => GlassSlider(
                value: value,
                neutralValue: 0.5,
                divisions: 10,
                showTicks: true,
                showThumb: thumb,
                minimumLabel: const Text('low'),
                maximumLabel: const Text('high'),
                onChanged: (double v) => set(() => value = v),
              ),
            ),
          ),
          direction: direction,
          textScale: 2,
          width: 320,
        );
        expect(tester.takeException(), isNull);
        final bool rtl = direction == TextDirection.rtl;
        expect(
          tester.getCenter(find.text('low')).dx < tester.getCenter(find.text('high')).dx,
          !rtl,
        );
        await tester.tap(
          find.descendant(of: find.byType(GlassSlider), matching: find.byType(LayoutBuilder)),
        );
        await tester.pumpAndSettle();
        expect(value, closeTo(0.5, 0.11));
      }
    }
  });

  testWidgets('tab badges are the value of their tab', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await pumpKit(
      tester,
      GlassTabBar(
        items: const <GlassTabItem>[
          GlassTabItem(label: 'Home', icon: _dot, badge: 3),
          GlassTabItem(label: 'News', icon: _dot, badge: 0),
        ],
        currentIndex: 0,
        onTap: (_) {},
      ),
    );
    expect(find.byType(GlassBadge), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(tester.getSemantics(find.bySemanticsLabel(RegExp('Home')).first).value, '3');
    semantics.dispose();
  });

  testWidgets('search tab turns into a field and the current tab ends it', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    bool active = false;
    final List<int> taps = <int>[];
    final List<String> typed = <String>[];
    await pumpKit(
      tester,
      StatefulBuilder(
        builder: (BuildContext context, StateSetter set) => GlassTabBar(
          items: const <GlassTabItem>[
            GlassTabItem(label: 'Home', icon: _dot),
            GlassTabItem(label: 'News', icon: _dot),
          ],
          currentIndex: 0,
          onTap: taps.add,
          accessory: const Text('Playing'),
          search: GlassTabSearch(
            active: active,
            onActiveChanged: (bool v) => set(() => active = v),
            onChanged: typed.add,
          ),
        ),
      ),
      width: 320,
      textScale: 2,
    );
    await tester.tap(find.bySemanticsLabel('Search'));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpAndSettle();
    expect(find.byType(GlassSearchBar), findsOneWidget);
    expect(find.text('Playing'), findsNothing);
    expect(find.semantics.byLabel(RegExp('News')), findsNothing);
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.enterText(find.byType(EditableText), 'lens');
    expect(typed, <String>['lens']);
    await tester.tap(find.bySemanticsLabel(RegExp('Home')).first);
    await tester.pumpAndSettle();
    expect(active, isFalse);
    expect(taps, isEmpty);
    expect(find.byType(GlassSearchBar), findsNothing);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('toolbar items: badge, prominent and without the shared glass', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await pumpKit(
      tester,
      GlassToolbar(
        children: <GlassToolbarEntry>[
          GlassToolbarGroup(<GlassToolbarItem>[
            GlassToolbarItem(icon: _dot, semanticsLabel: 'Inbox', badge: 4, onPressed: () {}),
            GlassToolbarItem(label: 'Save', prominent: true, onPressed: () {}),
            GlassToolbarItem(label: 'Bare', sharedBackground: false, onPressed: () {}),
            GlassToolbarItem(
              label: 'More',
              sharedBackground: false,
              onPressed: () {},
              menuItems: <GlassMenuItem>[GlassMenuItem(label: 'Copy', onSelected: () {})],
            ),
          ]),
        ],
      ),
    );
    expect(find.bySemanticsLabel('Inbox, 4'), findsOneWidget);
    // Only the two that share have glass.
    expect(find.byType(GlassSurface), findsOneWidget);
    expect(find.ancestor(of: find.text('Bare'), matching: find.byType(GlassSurface)), findsNothing);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('hard scroll edge covers, also with high contrast', (WidgetTester tester) async {
    for (final bool contrast in <bool>[false, true]) {
      await pumpKit(
        tester,
        MediaQuery(
          data: MediaQueryData(highContrast: contrast),
          child: const SizedBox(
            width: 200,
            height: 200,
            child: GlassScrollEdge(
              style: GlassScrollEdgeStyle.hard,
              top: 40,
              child: SizedBox.expand(),
            ),
          ),
        ),
      );
      expect(find.byType(ShaderMask), findsNothing);
      expect(
        find.descendant(of: find.byType(GlassScrollEdge), matching: find.byType(DecoratedBox)),
        findsOneWidget,
      );
    }
  });

  testWidgets('menu has sections, check marks, disabled rows and submenus', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    final List<String> chosen = <String>[];
    final FocusNode node = FocusNode();
    addTearDown(node.dispose);
    await pumpKit(
      tester,
      GlassMenuButton(
        semanticsLabel: 'Open menu',
        focusNode: node,
        items: <GlassMenuItem>[
          GlassMenuItem.section(
            title: 'Sort',
            items: <GlassMenuItem>[
              GlassMenuItem(label: 'Name', selected: true, onSelected: () {}),
              GlassMenuItem(label: 'Date', selected: false, onSelected: () {}),
            ],
          ),
          GlassMenuItem(label: 'Locked', enabled: false, onSelected: () => chosen.add('no')),
          GlassMenuItem.submenu(
            label: 'Share',
            subtitle: 'With others',
            items: <GlassMenuItem>[
              GlassMenuItem(label: 'Mail', onSelected: () => chosen.add('mail')),
            ],
          ),
        ],
        child: const Text('...'),
      ),
      textScale: 2,
      width: 320,
    );
    node.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Sort'), findsOneWidget);
    expect(find.text('With others'), findsOneWidget);
    await tester.tap(find.text('Locked'));
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(find.text('Name'), findsNothing);
    expect(find.bySemanticsLabel('Back from Share'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.text('Name'), findsOneWidget);
    // The focus is back on the submenu's row.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mail'));
    await tester.pumpAndSettle();
    expect(chosen, <String>['mail']);
    expect(find.byType(GlassContextMenu), findsNothing);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('sheet rests at detents, grows to the edges and drags away', (
    WidgetTester tester,
  ) async {
    await pumpKit(
      tester,
      Builder(
        builder: (BuildContext context) => GlassButton(
          onPressed: () => showGlassSheet<void>(
            context: context,
            detents: const <GlassSheetDetent>[GlassSheetDetent.medium, GlassSheetDetent.large],
            builder: (_) => const Text('Inside'),
          ),
          child: const Text('Open'),
        ),
      ),
      width: 400,
    );
    Rect panel() =>
        tester.getRect(find.ancestor(of: find.text('Inside'), matching: find.byType(GlassSurface)));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    // 640 high, less 10 at the top: half of it, floating.
    expect(panel().left, 8);
    expect(panel().height, closeTo(315 - 8, 0.5));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(panel().left, 0);
    expect(panel().top, closeTo(10, 0.5));
    await tester.drag(find.text('Inside'), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(panel().left, 8);
    await tester.drag(find.text('Inside'), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.text('Inside'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
