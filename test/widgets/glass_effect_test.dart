import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

GlassSurface _surface(WidgetTester tester) => tester.widget(find.byType(GlassSurface));

class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  @override
  Widget build(BuildContext context) => const Text('kept');
}

void main() {
  test('Glass values compose and compare', () {
    const Color red = Color(0xFFFF0000);
    final Glass glass = Glass.clear.tint(red).interactive();
    expect(glass.variant, GlassVariant.clear);
    expect(glass.tintColor, red);
    expect(glass.isInteractive, isTrue);
    expect(glass, Glass.clear.interactive().tint(red));
    expect(Glass.regular.interactive(false), Glass.regular);
  });

  testWidgets('glassEffect is a capsule of the theme, clear is less blurred', (
    WidgetTester tester,
  ) async {
    await pumpKit(tester, const Text('a').glassEffect());
    expect(_surface(tester).borderRadius, 999);
    expect(_surface(tester).spec, isNull);
    await pumpKit(tester, const Text('a').glassEffect(glass: Glass.clear));
    expect(_surface(tester).spec!.blurSigma, lessThan(AppleThemeData.dark().glass.blurSigma));
  });

  testWidgets('identity shows no glass and keeps the state of the content', (
    WidgetTester tester,
  ) async {
    await pumpKit(tester, const _Counter().glassEffect());
    final State<StatefulWidget> state = tester.state(find.byType(_Counter));
    await pumpKit(tester, const _Counter().glassEffect(glass: Glass.identity));
    expect(_surface(tester).presence, 0);
    expect(tester.state(find.byType(_Counter)), same(state));
    expect(find.text('kept'), findsOneWidget);
  });

  testWidgets('a circle is square and the ids go to the surface', (WidgetTester tester) async {
    await pumpKit(
      tester,
      const SizedBox(
        width: 60,
        height: 20,
      ).glassEffect(shape: const GlassShape.circle(), id: 'a', union: 'b'),
    );
    expect(tester.getSize(find.byType(GlassSurface)), const Size(60, 60));
    expect(_surface(tester).glassId, 'a');
    expect(_surface(tester).glassUnion, 'b');
  });

  testWidgets('interactive glass leaves the tap and focus to its content', (
    WidgetTester tester,
  ) async {
    int taps = 0;
    await pumpKit(
      tester,
      GestureDetector(
        onTap: () => taps++,
        child: const Text('go'),
      ).glassEffect(glass: Glass.regular.interactive()),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(_surface(tester).onPressed, isNull);
    expect(_surface(tester).interactive, isFalse);
  });

  testWidgets('concentric corners follow the container', (WidgetTester tester) async {
    late double inside;
    late double outside;
    await pumpKit(
      tester,
      Column(
        children: <Widget>[
          Builder(
            builder: (BuildContext context) {
              outside = GlassContainerShape.concentricRadius(context, inset: 8, minimum: 4);
              return const SizedBox();
            },
          ),
          GlassContainerShape(
            radius: 30,
            child: SizedBox(
              width: 100,
              height: 100,
              child: GlassConcentricRectangle(
                inset: 8,
                child: Builder(
                  builder: (BuildContext context) {
                    inside = GlassContainerShape.concentricRadius(context, inset: 2);
                    return const SizedBox.expand();
                  },
                ),
              ),
            ),
          ),
          const GlassSurface(
            child: GlassEffect(
              shape: GlassShape.concentric(inset: 10, minimum: 6),
              child: Text('x'),
            ),
          ),
        ],
      ),
    );
    expect(outside, 4);
    expect(inside, 20);
    expect(tester.widgetList<GlassSurface>(find.byType(GlassSurface)).last.borderRadius, 28);
  });

  testWidgets('button sizes grow, small ones still take a finger', (WidgetTester tester) async {
    final List<double> heights = <double>[];
    for (final GlassControlSize size in GlassControlSize.values) {
      int taps = 0;
      await pumpKit(
        tester,
        GlassButton(controlSize: size, onPressed: () => taps++, child: const Text('Go')),
      );
      heights.add(tester.getSize(find.byType(GlassSurface)).height);
      final Rect hit = tester.getRect(find.byType(GlassButton));
      expect(hit.height, greaterThanOrEqualTo(size.index < 2 ? 44 : heights.last));
      await tester.tapAt(hit.topCenter + const Offset(0, 2));
      expect(taps, 1, reason: '$size');
    }
    expect(heights, orderedEquals(<double>[...heights]..sort()));
  });

  testWidgets('circle and destructive buttons', (WidgetTester tester) async {
    await pumpKit(
      tester,
      GlassButton(
        shape: GlassButtonShape.circle,
        role: GlassActionRole.destructive,
        onPressed: () {},
        child: const Text('Remove'),
      ),
    );
    final Size size = tester.getSize(find.byType(GlassSurface));
    expect(size.width, size.height);
    final BuildContext text = tester.element(find.text('Remove'));
    expect(DefaultTextStyle.of(text).style.color, AppleThemeData.dark().colors.coral.line);
  });

  testWidgets('background extension mirrors beside the child, which alone takes input', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await pumpKit(
      tester,
      const SizedBox(
        width: 300,
        height: 200,
        child: GlassBackgroundExtension(
          extent: EdgeInsetsDirectional.only(start: 100, top: 40),
          child: Center(child: Text('hero')),
        ),
      ),
      direction: TextDirection.rtl,
    );
    // Beside, above and in the corner.
    expect(find.text('hero'), findsNWidgets(4));
    expect(find.bySemanticsLabel('hero'), findsOneWidget);
    final Rect all = tester.getRect(find.byType(GlassBackgroundExtension));
    final Rect child = tester.getRect(find.byKey(const ValueKey<String>('child')));
    expect(child.left, all.left);
    expect(child.right, all.right - 100);
    expect(child.top, all.top + 40);
    expect(tester.takeException(), isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    semantics.dispose();
  });
}
