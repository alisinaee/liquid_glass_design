import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

Widget _app(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('a plate is glass on its own and plain inside glass', (WidgetTester tester) async {
    await tester.pumpWidget(_app(const GlassPlate(radius: 16, child: Text('alone'))));
    expect(find.byType(GlassSurface), findsOneWidget);

    await tester.pumpWidget(
      _app(const GlassSurface(child: GlassPlate(radius: 16, child: Text('inside')))),
    );
    expect(find.byType(GlassSurface), findsOneWidget);
  });

  testWidgets('a segmented control inside glass adds no second glass', (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(
        GlassSurface(
          child: SizedBox(
            width: 280,
            child: GlassSegmentedControl<int>(
              children: const <int, Widget>{0: Text('a'), 1: Text('b')},
              groupValue: 0,
              onValueChanged: (int _) {},
            ),
          ),
        ),
      ),
    );
    expect(find.byType(GlassSurface), findsOneWidget);
  });

  testWidgets('a tab bar can be minimized part of the way', (WidgetTester tester) async {
    Future<double> widthOfSecondTab(double progress) async {
      await tester.pumpWidget(
        _app(
          GlassTabBar(
            items: const <GlassTabItem>[
              GlassTabItem(label: 'One', icon: Icon(Icons.home)),
              GlassTabItem(label: 'Two', icon: Icon(Icons.star)),
            ],
            currentIndex: 0,
            onTap: (int _) {},
            minimizeProgress: progress,
          ),
        ),
      );
      return tester.getSize(find.byType(GlassSurface).first).width;
    }

    final double open = await widthOfSecondTab(0);
    final double half = await widthOfSecondTab(0.5);
    final double small = await widthOfSecondTab(1);
    expect(half, lessThan(open));
    expect(small, lessThan(half));
  });

  testWidgets('a sheet can dim the page less', (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (BuildContext context) => GestureDetector(
            onTap: () => showGlassSheet<void>(
              context: context,
              barrierColor: const Color(0x1A000000),
              builder: (BuildContext _) => const Text('sheet'),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color,
      const Color(0x1A000000),
    );
  });
}
