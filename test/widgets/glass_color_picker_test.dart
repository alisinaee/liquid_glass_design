import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

void main() {
  late List<Color> log;

  Widget picker({GlassColorPickerStyle style = GlassColorPickerStyle.inline, bool opacity = true}) {
    Color color = const Color(0x80007AFF);
    log = <Color>[];
    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) => SizedBox(
        width: 320,
        child: Center(
          child: GlassColorPicker(
            color: color,
            style: style,
            supportsOpacity: opacity,
            semanticsLabel: 'Ink',
            onChanged: (Color next) {
              log.add(next);
              setState(() => color = next);
            },
          ),
        ),
      ),
    );
  }

  testWidgets('a swatch keeps the opacity', (WidgetTester tester) async {
    await pumpKit(tester, Center(child: picker()));
    await tester.tap(find.bySemanticsLabel('#FF3B30'));
    await tester.pumpAndSettle();
    expect(log.single.toARGB32(), 0x80FF3B30);
    expect(find.text('#FF3B30'), findsOneWidget);
  });

  testWidgets('the spectrum takes taps and arrow keys', (WidgetTester tester) async {
    await pumpKit(tester, Center(child: picker()));
    await tester.tap(find.text('Spectrum'));
    await tester.pumpAndSettle();
    final Finder area = find.byWidgetPredicate(
      (Widget w) => w is CustomPaint && w.size.height == 160,
    );
    await tester.tapAt(tester.getTopLeft(area) + const Offset(1, 80));
    expect(log.last.r, greaterThan(0.95));
    expect(log.last.g, lessThan(0.1));
    for (int i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    }
    final int before = log.length;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(log.length, before + 1);
  });

  testWidgets('sliders change one channel, and opacity can be left out', (
    WidgetTester tester,
  ) async {
    await pumpKit(tester, Center(child: picker()));
    await tester.tap(find.text('Sliders'));
    await tester.pumpAndSettle();
    expect(find.byType(GlassSlider), findsNWidgets(4));
    final Finder red = find.byType(GlassSlider).first;
    await tester.tapAt(tester.getCenter(red) + Offset(tester.getSize(red).width / 2 - 1, 0));
    await tester.pumpAndSettle();
    expect(log.last.r, 1);
    expect(log.last.b, 1);
    await pumpKit(tester, Center(child: picker(opacity: false)));
    expect(find.text('Opacity'), findsNothing);
  });

  testWidgets('the well opens a popover and reads out the colour', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpKit(tester, Center(child: picker(style: GlassColorPickerStyle.compact)));
    expect(tester.getSemantics(find.bySemanticsLabel('Ink')), isSemantics(value: '#007AFF'));
    await tester.tap(find.bySemanticsLabel('Ink'));
    await tester.pumpAndSettle();
    expect(find.text('Grid'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Grid'), findsNothing);
    handle.dispose();
  });

  testWidgets('large text right to left does not overflow', (WidgetTester tester) async {
    await pumpKit(
      tester,
      Center(child: SingleChildScrollView(child: picker())),
      textScale: 2.5,
      width: 320,
      direction: TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });
}
