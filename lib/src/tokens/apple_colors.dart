import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// A foreground/plate semantic accent pair used for Apple HIG badges and icons.
@immutable
class AppleAccentPair {
  /// Creates an accent pair with a [line] stroke color and filled [plate] color.
  const AppleAccentPair({
    required this.line,
    required this.plate,
  });

  /// Crisp foreground line or glyph color.
  final Color line;

  /// Filled rounded-square icon plate color.
  final Color plate;

  /// Linearly interpolates between two [AppleAccentPair] values.
  static AppleAccentPair lerp(
    AppleAccentPair a,
    AppleAccentPair b,
    double t,
  ) =>
      AppleAccentPair(
        line: Color.lerp(a.line, b.line, t)!,
        plate: Color.lerp(a.plate, b.plate, t)!,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppleAccentPair &&
        other.line == line &&
        other.plate == plate;
  }

  @override
  int get hashCode => Object.hash(line, plate);
}

/// Semantic Apple HIG color palette with WCAG contrast helpers.
@immutable
class AppleColorScheme {
  /// Creates a semantic [AppleColorScheme].
  const AppleColorScheme({
    required this.brightness,
    required this.label,
    required this.secondaryLabel,
    required this.systemBackground,
    required this.elevatedBackground,
    required this.separator,
    required this.vibrancyTint,
    required this.sky,
    required this.violet,
    required this.indigo,
    required this.green,
    required this.amber,
    required this.orange,
    required this.pink,
    required this.coral,
    required this.teal,
    required this.grey,
  });

  /// Light Apple HIG color scheme with WCAG AA foreground/background pairs.
  static const AppleColorScheme light = AppleColorScheme(
    brightness: Brightness.light,
    label: Color(0xFF0A0A0B),
    secondaryLabel: Color(0xFF52525B),
    systemBackground: Color(0xFFFFFFFF),
    elevatedBackground: Color(0xFFF2F2F7),
    separator: Color(0xFFD1D1D6),
    vibrancyTint: Color(0xB8FFFFFF),
    sky: AppleAccentPair(line: Color(0xFF0070E0), plate: Color(0xFF0A84FF)),
    violet: AppleAccentPair(line: Color(0xFF7B38C9), plate: Color(0xFFA550F0)),
    indigo: AppleAccentPair(line: Color(0xFF4745C8), plate: Color(0xFF5E5CE6)),
    green: AppleAccentPair(line: Color(0xFF1A843B), plate: Color(0xFF2BB856)),
    amber: AppleAccentPair(line: Color(0xFF9C5E00), plate: Color(0xFFFF9F0A)),
    orange: AppleAccentPair(line: Color(0xFFB94311), plate: Color(0xFFFF6B2C)),
    pink: AppleAccentPair(line: Color(0xFFB51E50), plate: Color(0xFFF5386F)),
    coral: AppleAccentPair(line: Color(0xFFB82920), plate: Color(0xFFF0453A)),
    teal: AppleAccentPair(line: Color(0xFF0B7D71), plate: Color(0xFF14B0A0)),
    grey: AppleAccentPair(line: Color(0xFF545458), plate: Color(0xFF6E6E73)),
  );

  /// Dark Apple HIG color scheme with WCAG AA foreground/background pairs.
  static const AppleColorScheme dark = AppleColorScheme(
    brightness: Brightness.dark,
    label: Color(0xFFF5F5F7),
    secondaryLabel: Color(0xFFA5A5AD),
    systemBackground: Color(0xFF0B0B0C),
    elevatedBackground: Color(0xFF1C1C1F),
    separator: Color(0xFF2C2C31),
    vibrancyTint: Color(0xA6121214),
    sky: AppleAccentPair(line: Color(0xFF38BDF8), plate: Color(0xFF0A84FF)),
    violet: AppleAccentPair(line: Color(0xFFA78BFA), plate: Color(0xFFA550F0)),
    indigo: AppleAccentPair(line: Color(0xFF818CF8), plate: Color(0xFF5E5CE6)),
    green: AppleAccentPair(line: Color(0xFF34D399), plate: Color(0xFF2BB856)),
    amber: AppleAccentPair(line: Color(0xFFFBBF24), plate: Color(0xFFFF9F0A)),
    orange: AppleAccentPair(line: Color(0xFFFB923C), plate: Color(0xFFFF6B2C)),
    pink: AppleAccentPair(line: Color(0xFFF472B6), plate: Color(0xFFF5386F)),
    coral: AppleAccentPair(line: Color(0xFFF87171), plate: Color(0xFFF0453A)),
    teal: AppleAccentPair(line: Color(0xFF2DD4BF), plate: Color(0xFF14B0A0)),
    grey: AppleAccentPair(line: Color(0xFFC7C7CC), plate: Color(0xFF6E6E73)),
  );

  /// High-contrast dark palette aligned with the flagship glass showcase.
  static const AppleColorScheme resWeb = AppleColorScheme(
    brightness: Brightness.dark,
    label: Color(0xFFFBFBFB),
    secondaryLabel: Color(0xFFC7C7CC),
    systemBackground: Color(0xFF09090A),
    elevatedBackground: Color(0xFF17171A),
    separator: Color(0x57FFFFFF),
    vibrancyTint: Color(0xB309090A),
    sky: AppleAccentPair(line: Color(0xFF38BDF8), plate: Color(0xFF0A84FF)),
    violet: AppleAccentPair(line: Color(0xFFA78BFA), plate: Color(0xFFA550F0)),
    indigo: AppleAccentPair(line: Color(0xFF818CF8), plate: Color(0xFF5E5CE6)),
    green: AppleAccentPair(line: Color(0xFF34D399), plate: Color(0xFF2BB856)),
    amber: AppleAccentPair(line: Color(0xFFFBBF24), plate: Color(0xFFFF9F0A)),
    orange: AppleAccentPair(line: Color(0xFFFB923C), plate: Color(0xFFFF6B2C)),
    pink: AppleAccentPair(line: Color(0xFFF472B6), plate: Color(0xFFF5386F)),
    coral: AppleAccentPair(line: Color(0xFFF87171), plate: Color(0xFFF0453A)),
    teal: AppleAccentPair(line: Color(0xFF2DD4BF), plate: Color(0xFF14B0A0)),
    grey: AppleAccentPair(line: Color(0xFFC7C7CC), plate: Color(0xFF6E6E73)),
  );

  /// Scheme brightness.
  final Brightness brightness;

  /// Primary text and icon ink.
  final Color label;

  /// Secondary muted text ink.
  final Color secondaryLabel;

  /// Base opaque canvas background.
  final Color systemBackground;

  /// Elevated card or Tier 3 accessible surface background.
  final Color elevatedBackground;

  /// Hairline divider and border color.
  final Color separator;

  /// Translucent vibrancy tint applied over glass layers.
  final Color vibrancyTint;

  /// Semantic sky accent pair.
  final AppleAccentPair sky;

  /// Semantic violet accent pair.
  final AppleAccentPair violet;

  /// Semantic indigo accent pair.
  final AppleAccentPair indigo;

  /// Semantic green accent pair.
  final AppleAccentPair green;

  /// Semantic amber accent pair.
  final AppleAccentPair amber;

  /// Semantic orange accent pair.
  final AppleAccentPair orange;

  /// Semantic pink accent pair.
  final AppleAccentPair pink;

  /// Semantic coral accent pair.
  final AppleAccentPair coral;

  /// Semantic teal accent pair.
  final AppleAccentPair teal;

  /// Semantic neutral grey accent pair.
  final AppleAccentPair grey;

  /// Computes the WCAG 2.1 contrast ratio between [foreground] and
  /// [background] (range `1.0` to `21.0`).
  static double contrastRatio(Color foreground, Color background) {
    final double l1 = _relativeLuminance(foreground);
    final double l2 = _relativeLuminance(background);
    final double lighter = math.max(l1, l2);
    final double darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  static double _relativeLuminance(Color color) {
    double linearize(double channel) {
      if (channel <= 0.04045) {
        return channel / 12.92;
      }
      return math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
    }

    final double r = linearize(color.r);
    final double g = linearize(color.g);
    final double b = linearize(color.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  /// Returns a copy with selectively replaced fields.
  AppleColorScheme copyWith({
    Brightness? brightness,
    Color? label,
    Color? secondaryLabel,
    Color? systemBackground,
    Color? elevatedBackground,
    Color? separator,
    Color? vibrancyTint,
    AppleAccentPair? sky,
    AppleAccentPair? violet,
    AppleAccentPair? indigo,
    AppleAccentPair? green,
    AppleAccentPair? amber,
    AppleAccentPair? orange,
    AppleAccentPair? pink,
    AppleAccentPair? coral,
    AppleAccentPair? teal,
    AppleAccentPair? grey,
  }) =>
      AppleColorScheme(
        brightness: brightness ?? this.brightness,
        label: label ?? this.label,
        secondaryLabel: secondaryLabel ?? this.secondaryLabel,
        systemBackground: systemBackground ?? this.systemBackground,
        elevatedBackground: elevatedBackground ?? this.elevatedBackground,
        separator: separator ?? this.separator,
        vibrancyTint: vibrancyTint ?? this.vibrancyTint,
        sky: sky ?? this.sky,
        violet: violet ?? this.violet,
        indigo: indigo ?? this.indigo,
        green: green ?? this.green,
        amber: amber ?? this.amber,
        orange: orange ?? this.orange,
        pink: pink ?? this.pink,
        coral: coral ?? this.coral,
        teal: teal ?? this.teal,
        grey: grey ?? this.grey,
      );

  /// Linearly interpolates between two [AppleColorScheme] instances.
  static AppleColorScheme lerp(
    AppleColorScheme a,
    AppleColorScheme b,
    double t,
  ) =>
      AppleColorScheme(
        brightness: t < 0.5 ? a.brightness : b.brightness,
        label: Color.lerp(a.label, b.label, t)!,
        secondaryLabel: Color.lerp(a.secondaryLabel, b.secondaryLabel, t)!,
        systemBackground:
            Color.lerp(a.systemBackground, b.systemBackground, t)!,
        elevatedBackground:
            Color.lerp(a.elevatedBackground, b.elevatedBackground, t)!,
        separator: Color.lerp(a.separator, b.separator, t)!,
        vibrancyTint: Color.lerp(a.vibrancyTint, b.vibrancyTint, t)!,
        sky: AppleAccentPair.lerp(a.sky, b.sky, t),
        violet: AppleAccentPair.lerp(a.violet, b.violet, t),
        indigo: AppleAccentPair.lerp(a.indigo, b.indigo, t),
        green: AppleAccentPair.lerp(a.green, b.green, t),
        amber: AppleAccentPair.lerp(a.amber, b.amber, t),
        orange: AppleAccentPair.lerp(a.orange, b.orange, t),
        pink: AppleAccentPair.lerp(a.pink, b.pink, t),
        coral: AppleAccentPair.lerp(a.coral, b.coral, t),
        teal: AppleAccentPair.lerp(a.teal, b.teal, t),
        grey: AppleAccentPair.lerp(a.grey, b.grey, t),
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppleColorScheme &&
        other.brightness == brightness &&
        other.label == label &&
        other.secondaryLabel == secondaryLabel &&
        other.systemBackground == systemBackground &&
        other.elevatedBackground == elevatedBackground &&
        other.separator == separator &&
        other.vibrancyTint == vibrancyTint &&
        other.sky == sky &&
        other.violet == violet &&
        other.indigo == indigo &&
        other.green == green &&
        other.amber == amber &&
        other.orange == orange &&
        other.pink == pink &&
        other.coral == coral &&
        other.teal == teal &&
        other.grey == grey;
  }

  @override
  int get hashCode => Object.hash(
        brightness,
        label,
        secondaryLabel,
        systemBackground,
        elevatedBackground,
        separator,
        vibrancyTint,
        sky,
        violet,
        indigo,
        green,
        amber,
        orange,
        pink,
        coral,
        teal,
        grey,
      );
}
