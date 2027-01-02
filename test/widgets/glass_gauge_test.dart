import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'kit_helpers.dart';

void main() {
  testWidgets('both styles read out label and value, kept in range', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpKit(
      tester,
      const Center(
        child: SizedBox(
          width: 260,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              GlassGauge.linear(value: 0.5, label: 'Disk', minLabel: '0', maxLabel: '1 TB'),
              GlassGauge.circular(
                value: 140,
                max: 100,
                label: 'Speed',
                currentValueLabel: '140',
                gradient: <Color>[Color(0xFF00FF00), Color(0xFFFF0000)],
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSemantics(find.bySemanticsLabel('Disk')), isSemantics(value: '50%'));
    expect(tester.getSemantics(find.bySemanticsLabel('Speed')), isSemantics(value: '140'));
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('large text right to left does not overflow', (WidgetTester tester) async {
    await pumpKit(
      tester,
      const Center(
        child: SizedBox(
          width: 280,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              GlassGauge.linear(value: 0.2, label: 'A rather long label of a gauge'),
              GlassGauge.circular(value: 0.9, label: 'CPU', minLabel: '0', maxLabel: '100'),
            ],
          ),
        ),
      ),
      textScale: 2.5,
      direction: TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });
}
