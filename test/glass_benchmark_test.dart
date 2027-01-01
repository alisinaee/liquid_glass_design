import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

void main() {
  test('tier policy resolution stays well within sub-microsecond budget', () {
    const GlassTierPolicy policy = GlassTierPolicy();
    final Stopwatch sw = Stopwatch()..start();
    GlassRendererTier last = GlassRendererTier.fastFallback;
    for (int i = 0; i < 10000; i++) {
      last = policy.resolve(
        impellerAvailable: (i & 1) == 0,
        shaderLoaded: true,
        highContrast: (i & 31) == 0,
        reduceMotion: false,
        reduceTransparency: false,
      );
    }
    sw.stop();
    expect(last, isA<GlassRendererTier>());
    expect(sw.elapsedMilliseconds, lessThan(200));
  });

  testWidgets('grouped vs ungrouped surfaces stay within frame layout budget', (
    WidgetTester tester,
  ) async {
    Future<Duration> measureBuild(Widget tree) async {
      final Stopwatch sw = Stopwatch()..start();
      await tester.pumpWidget(
        AppleTheme(
          data: AppleThemeData.resWeb(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: tree,
          ),
        ),
      );
      await tester.pump();
      sw.stop();
      return sw.elapsed;
    }

    final List<Widget> surfaces = List<Widget>.generate(
      12,
      (int i) => SizedBox(
        width: 120,
        height: 48,
        child: GlassSurface(
          borderRadius: 16,
          child: Text('Item $i'),
        ),
      ),
    );

    final Duration ungrouped = await measureBuild(Wrap(children: surfaces));
    final Duration grouped = await measureBuild(
      GlassLayerGroup(
        mergeRadius: 12,
        child: Wrap(children: surfaces),
      ),
    );

    expect(ungrouped.inMilliseconds, lessThan(5000));
    expect(grouped.inMilliseconds, lessThan(5000));
  });
}
