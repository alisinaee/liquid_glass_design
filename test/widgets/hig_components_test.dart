import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design/src/engine/glass_render.dart';

Widget _wrap({
  required Widget child,
  AppleThemeData? theme,
  MediaQueryData? mediaQuery,
}) {
  final Widget themed = AppleTheme(
    data: theme ?? AppleThemeData.dark(),
    child: MediaQuery(
      data: mediaQuery ?? const MediaQueryData(size: Size(1200, 800)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: WidgetsApp(
          color: const Color(0xFF0A84FF),
          pageRouteBuilder: <T>(
            RouteSettings settings,
            WidgetBuilder builder,
          ) =>
              PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (BuildContext context, _, __) => builder(context),
          ),
          home: Center(child: child),
        ),
      ),
    ),
  );
  return themed;
}

GlassRendererTier drawnWith(WidgetTester tester) =>
    tester.allRenderObjects.whereType<RenderGlass>().first.tier;

void main() {
  group('GlassButton', () {
    testWidgets('renders all variants and fires onPressed', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _wrap(
          child: Wrap(
            spacing: 8,
            children: <Widget>[
              GlassButton(
                variant: GlassButtonVariant.prominent,
                onPressed: () => taps++,
                child: const Text('Prominent'),
              ),
              GlassButton(
                onPressed: () => taps++,
                child: const Text('Regular'),
              ),
              GlassButton(
                variant: GlassButtonVariant.tinted,
                onPressed: () => taps++,
                child: const Text('Tinted'),
              ),
              GlassButton(
                variant: GlassButtonVariant.icon,
                semanticsLabel: 'Add item',
                onPressed: () => taps++,
                child: const Text('+'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Prominent'));
      await tester.tap(find.text('Regular'));
      await tester.tap(find.text('Tinted'));
      await tester.tap(find.text('+'));
      expect(taps, 4);
    });

    testWidgets('disabled button suppresses callback and renders in Tier 3', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          theme: AppleThemeData.light(
            tierPolicy: const GlassTierPolicy(
              forcedTier: GlassRendererTier.accessible,
            ),
          ),
          child: const GlassButton(
            onPressed: null,
            semanticsLabel: 'Disabled action',
            child: Text('Disabled'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Disabled'), findsOneWidget);
      expect(drawnWith(tester), GlassRendererTier.accessible);
    });
  });

  group('GlassSegmentedControl', () {
    testWidgets('selects segments and ignores taps when disabled', (
      WidgetTester tester,
    ) async {
      String selected = 'a';
      await tester.pumpWidget(
        _wrap(
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SizedBox(
                width: 280,
                child: GlassSegmentedControl<String>(
                  groupValue: selected,
                  onValueChanged: (String value) =>
                      setState(() => selected = value),
                  children: const <String, Widget>{
                    'a': Text('Site'),
                    'b': Text('Lab'),
                    'c': Text('Paper'),
                  },
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lab'));
      await tester.pumpAndSettle();
      expect(selected, 'b');

      await tester.pumpWidget(
        _wrap(
          child: const SizedBox(
            width: 280,
            child: GlassSegmentedControl<String>(
              groupValue: 'a',
              onValueChanged: null,
              children: <String, Widget>{
                'a': Text('One'),
                'b': Text('Two'),
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Two'), warnIfMissed: false);
      expect(find.text('One'), findsOneWidget);
    });
  });

  group('GlassSwitch', () {
    testWidgets('toggles when enabled', (WidgetTester tester) async {
      bool value = false;
      await tester.pumpWidget(
        _wrap(
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                GlassSwitch(
              value: value,
              semanticsLabel: 'Dark Glass',
              onChanged: (bool next) => setState(() => value = next),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(GlassSwitch));
      await tester.pumpAndSettle();
      expect(value, isTrue);
    });

    testWidgets('disabled switch lets ancestor GestureDetector receive taps', (
      WidgetTester tester,
    ) async {
      int parentTaps = 0;
      await tester.pumpWidget(
        _wrap(
          child: GestureDetector(
            onTap: () => parentTaps++,
            child: const GlassSwitch(
              value: true,
              onChanged: null,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(GlassSwitch));
      await tester.pump();
      expect(parentTaps, 1);
    });
  });

  group('GlassSlider', () {
    testWidgets('updates value on horizontal drag and snaps divisions', (
      WidgetTester tester,
    ) async {
      double current = 0.0;
      await tester.pumpWidget(
        _wrap(
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) => SizedBox(
              width: 240,
              child: GlassSlider(
                value: current,
                max: 10,
                divisions: 5,
                onChanged: (double v) => setState(() => current = v),
              ),
            ),
          ),
        ),
      );

      await tester.drag(find.byType(GlassSlider), const Offset(120, 0));
      await tester.pump();
      expect(current, greaterThan(0));
      expect(current % 2.0, closeTo(0.0, 0.001));
    });
  });

  group('GlassTabBar', () {
    testWidgets('switches tabs and invokes trailing search action', (
      WidgetTester tester,
    ) async {
      int active = 0;
      int searchTaps = 0;
      await tester.pumpWidget(
        _wrap(
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                GlassTabBar(
              currentIndex: active,
              onTap: (int idx) => setState(() => active = idx),
              searchIcon: const Text('S'),
              onSearchTap: () => searchTaps++,
              items: const <GlassTabItem>[
                GlassTabItem(label: 'Home', icon: Text('H')),
                GlassTabItem(label: 'Work', icon: Text('W')),
                GlassTabItem(label: 'Lab', icon: Text('L')),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Work'));
      await tester.pumpAndSettle();
      expect(active, 1);

      await tester.tap(find.text('S'));
      expect(searchTaps, 1);
    });
  });

  group('GlassNavigationBar & SliverGlassNavigationBar', () {
    testWidgets('renders toolbar and collapsing sliver header cleanly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          child: SizedBox(
            width: 400,
            height: 500,
            child: Column(
              children: <Widget>[
                const GlassNavigationBar(title: Text('Toolbar')),
                Expanded(
                  child: CustomScrollView(
                    slivers: <Widget>[
                      const SliverGlassNavigationBar(
                        title: Text('Collapsing'),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, int i) => SizedBox(
                            height: 60,
                            child: Text('Row $i'),
                          ),
                          childCount: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Toolbar'), findsOneWidget);
      expect(find.text('Collapsing'), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -160));
      await tester.pumpAndSettle();
      expect(find.text('Collapsing'), findsOneWidget);
    });
  });

  group('Overlays & SplitView', () {
    testWidgets('GlassContextMenu fires action callback', (
      WidgetTester tester,
    ) async {
      bool deleted = false;
      await tester.pumpWidget(
        _wrap(
          child: GlassContextMenu(
            items: <GlassMenuItem>[
              GlassMenuItem(label: 'Open', onSelected: () {}),
              GlassMenuItem(
                label: 'Delete',
                destructive: true,
                onSelected: () => deleted = true,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Delete'));
      expect(deleted, isTrue);
    });

    testWidgets('GlassPopover and GlassSplitView render and collapse sidebar', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          child: const SizedBox(
            width: 900,
            height: 500,
            child: GlassSplitView(
              sidebar: Text('Nav Rail'),
              detail: GlassPopover(child: Text('Detail Body')),
            ),
          ),
        ),
      );
      expect(find.text('Nav Rail'), findsOneWidget);
      expect(find.text('Detail Body'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          child: const SizedBox(
            width: 900,
            height: 500,
            child: GlassSplitView(
              sidebarCollapsed: true,
              sidebar: Text('Nav Rail'),
              detail: Text('Expanded Detail'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nav Rail'), findsNothing);
      expect(find.text('Expanded Detail'), findsOneWidget);
    });

    testWidgets('showGlassSheet renders on compact and desktop viewports', (
      WidgetTester tester,
    ) async {
      for (final Size size in const <Size>[Size(390, 844), Size(1440, 900)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _wrap(
            mediaQuery: MediaQueryData(size: size),
            child: Builder(
              builder: (BuildContext context) => GlassButton(
                onPressed: () => showGlassSheet<void>(
                  context: context,
                  builder: (_) => const Text('Sheet Body'),
                ),
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();
        expect(find.text('Sheet Body'), findsOneWidget);
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
      }
    });
  });
}
