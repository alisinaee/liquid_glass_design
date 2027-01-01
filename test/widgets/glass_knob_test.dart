import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';
import 'package:liquid_glass_design/src/widgets/glass_knob.dart';

Widget _app(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: SizedBox(width: 260, child: Center(child: child)),
  ),
);

bool _held(WidgetTester tester) => tester.widget<GlassKnob>(find.byType(GlassKnob)).touched;

void main() {
  for (final (String name, Widget control) in <(String, Widget)>[
    ('switch', GlassSwitch(value: false, onChanged: (_) {})),
    ('slider', GlassSlider(value: 0.5, onChanged: (_) {})),
  ]) {
    testWidgets('the $name knob is glass only while touched and then rests', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(control));
      expect(_held(tester), isFalse);
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(GlassKnob)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(_held(tester), isTrue);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_held(tester), isFalse);
      expect(tester.binding.transientCallbackCount, 0);
    });
  }

  testWidgets('a scroll edge with a colour makes no mask layer', (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(
        const GlassScrollEdge(
          top: 20,
          bottom: 20,
          color: Color(0xFF000000),
          child: SizedBox(height: 100),
        ),
      ),
    );
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(DecoratedBox), findsNWidgets(2));
  });
}
