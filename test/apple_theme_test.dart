import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

void main() {
  group('AppleColorScheme WCAG contrast', () {
    for (final (String name, AppleColorScheme scheme)
        in <(String, AppleColorScheme)>[
      ('light', AppleColorScheme.light),
      ('dark', AppleColorScheme.dark),
      ('resWeb', AppleColorScheme.resWeb),
    ]) {
      test('$name foreground/background pairs meet WCAG AA (>= 4.5:1)', () {
        expect(
          AppleColorScheme.contrastRatio(scheme.label, scheme.systemBackground),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          AppleColorScheme.contrastRatio(
            scheme.label,
            scheme.elevatedBackground,
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          AppleColorScheme.contrastRatio(
            scheme.secondaryLabel,
            scheme.systemBackground,
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          AppleColorScheme.contrastRatio(
            scheme.secondaryLabel,
            scheme.elevatedBackground,
          ),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  });

  group('AppleTypography & AppleRadii', () {
    test('tabularFigures enables tabular numeral font feature', () {
      final AppleTypography type = AppleTypography.standard();
      final TextStyle tabular = AppleTypography.tabularFigures(type.body);
      expect(
        tabular.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(tabular.fontSize, 17);
    });

    test('AppleRadii.scaled adapts for compact width and short landscape', () {
      const AppleRadii radii = AppleRadii.standard;
      expect(
        radii.scaled(radii.card, viewportWidth: 1024, viewportHeight: 768),
        38.0,
      );
      expect(
        radii.scaled(radii.card, viewportWidth: 390, viewportHeight: 844),
        closeTo(38.0 * 0.82, 1e-6),
      );
      expect(
        radii.scaled(radii.card, viewportWidth: 844, viewportHeight: 390),
        closeTo(38.0 * 0.70, 1e-6),
      );
    });

    test('AppleSpacing.hairline computes inverse devicePixelRatio', () {
      expect(AppleSpacing.hairline(2.0), closeTo(0.5, 1e-6));
      expect(AppleSpacing.hairline(3.0), closeTo(1.0 / 3.0, 1e-6));
      expect(AppleSpacing.hairline(0.0), 1.0);
    });
  });

  group('AppleThemeData & AppleTheme', () {
    test('copyWith, lerp, equality, and hashCode work as expected', () {
      final AppleThemeData light = AppleThemeData.light();
      final AppleThemeData dark = AppleThemeData.dark();
      final AppleThemeData resWeb = AppleThemeData.resWeb();

      expect(light, AppleThemeData.light());
      expect(light.hashCode, AppleThemeData.light().hashCode);
      expect(light == dark, isFalse);
      expect(resWeb.brightness, Brightness.dark);

      final AppleThemeData mid = AppleThemeData.lerp(light, dark, 0.5);
      expect(mid.brightness, Brightness.dark);
      expect(mid.colors.label, isNot(light.colors.label));
    });

    testWidgets('AppleTheme exposes tokens via of() and maybeOf()',
        (WidgetTester tester) async {
      final AppleThemeData expected = AppleThemeData.resWeb();
      AppleThemeData? captured;
      AppleThemeData? outside;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: <Widget>[
              Builder(
                builder: (BuildContext context) {
                  outside = AppleTheme.maybeOf(context);
                  return const SizedBox.shrink();
                },
              ),
              AppleTheme(
                data: expected,
                child: Builder(
                  builder: (BuildContext context) {
                    captured = AppleTheme.of(context);
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      );

      expect(outside, isNull);
      expect(captured, expected);
    });
  });
}
