import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

const Widget _dot = SizedBox(width: 18, height: 18);

GlassToolbar _toolbar(VoidCallback onEdit) => GlassToolbar(
  children: <GlassToolbarEntry>[
    GlassToolbarGroup(<GlassToolbarItem>[GlassToolbarItem(label: 'Edit', onPressed: onEdit)]),
    const GlassToolbarSpacer.flexible(),
    GlassToolbarGroup(<GlassToolbarItem>[
      GlassToolbarItem(icon: _dot, semanticsLabel: 'Share', onPressed: () {}),
      GlassToolbarItem(icon: _dot, semanticsLabel: 'Delete', onPressed: () {}),
    ]),
  ],
);

GlassTabBar _tabs({
  bool minimized = false,
  ValueChanged<int>? onTap,
  Widget? accessory,
  int current = 1,
}) => GlassTabBar(
  items: const <GlassTabItem>[
    GlassTabItem(label: 'Home', icon: _dot),
    GlassTabItem(label: 'Library', icon: _dot),
    GlassTabItem(label: 'Settings', icon: _dot),
  ],
  currentIndex: current,
  onTap: onTap ?? (_) {},
  minimized: minimized,
  accessory: accessory,
  searchIcon: _dot,
  onSearchTap: () {},
);

void main() {
  for (final Brightness brightness in Brightness.values) {
    testWidgets('bars render in ${brightness.name} at 320 px and text scale 2', (
      WidgetTester tester,
    ) async {
      await pumpKit(
        tester,
        Column(
          children: <Widget>[
            _toolbar(() {}),
            const GlassSearchBar(),
            const GlassButtonGroup(
              items: <GlassToolbarItem>[GlassToolbarItem(label: 'One', onPressed: null)],
            ),
            _tabs(accessory: const Text('Now playing')),
            _tabs(accessory: const Text('Now playing'), minimized: true),
            const Expanded(child: GlassScrollEdge(top: 20, bottom: 20, child: SizedBox.expand())),
          ],
        ),
        brightness: brightness,
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('toolbar action fires by tap and keyboard and is labelled', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    int edits = 0;
    await pumpKit(tester, _toolbar(() => edits++));
    await tester.tap(find.text('Edit'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(edits, 2);
    expect(find.bySemanticsLabel('Share'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('search bar types, clears with Escape and with its button', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    final List<String> changes = <String>[];
    await pumpKit(tester, GlassSearchBar(onChanged: changes.add, autofocus: true));
    await tester.enterText(find.byType(EditableText), 'glass');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'lens');
    await tester.pump();
    expect(find.bySemanticsLabel('Clear text'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Clear text'));
    expect(changes, <String>['glass', '', 'lens', '']);
    semantics.dispose();
  });

  testWidgets('minimized tab bar keeps only the current item', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    final List<int> taps = <int>[];
    await pumpKit(tester, _tabs(minimized: true, onTap: taps.add));
    expect(find.bySemanticsLabel(RegExp('Home')), findsNothing);
    await tester.tap(find.bySemanticsLabel(RegExp('Library')).first);
    expect(taps, <int>[1]);
    expect(tester.hasRunningAnimations, isFalse);
    semantics.dispose();
  });

  testWidgets('tab bar pill follows the current item right to left', (WidgetTester tester) async {
    await pumpKit(tester, _tabs(current: 0), direction: TextDirection.rtl);
    final Rect pill = tester.getRect(find.byType(AnimatedPositionedDirectional));
    expect(pill.contains(tester.getCenter(find.text('Home'))), isTrue);
  });

  testWidgets('tab bar moves to minimized and back without overflow, then rests', (
    WidgetTester tester,
  ) async {
    bool minimized = false;
    late StateSetter update;
    await pumpKit(
      tester,
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          update = setState;
          return _tabs(minimized: minimized, accessory: const Text('Now playing'));
        },
      ),
      width: 320,
      textScale: 2,
    );
    for (final bool next in <bool>[true, false]) {
      update(() => minimized = next);
      await tester.pump();
      for (int i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpAndSettle();
    }
    expect(tester.hasRunningAnimations, isFalse);
  });
}
