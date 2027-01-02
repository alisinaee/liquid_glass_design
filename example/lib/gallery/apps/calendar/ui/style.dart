/// The colours and type of the calendar, from the theme around it: light and dark, the
/// calendar colours, and the text of every part.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../../shared.dart';

const List<(String, Color)> calendarColors = <(String, Color)>[
  ('Blue', Color(0xFF0A84FF)),
  ('Violet', Color(0xFFA259E6)),
  ('Green', Color(0xFF27AE60)),
  ('Orange', Color(0xFFF5822A)),
  ('Teal', Color(0xFF0FA8A0)),
  ('Pink', Color(0xFFF0468A)),
  ('Yellow', Color(0xFFE5A50A)),
  ('Indigo', Color(0xFF5E5CE6)),
  ('Red', Color(0xFFE5484D)),
  ('Graphite', Color(0xFF7C818C)),
];

@immutable
class Style {
  const Style._({
    required this.dark,
    required this.theme,
    required this.page,
    required this.raised,
    required this.line,
    required this.faintLine,
    required this.ink,
    required this.dim,
    required this.faint,
    required this.accent,
    required this.onAccent,
  });

  factory Style.of(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool dark = theme.brightness == Brightness.dark;
    final bool contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final Color accent =
        AppLook.of(context)?.tint?.withValues(alpha: 1) ??
        const Color(0xFFD93A34);
    return Style._(
      dark: dark,
      theme: theme,
      page: dark ? const Color(0xFF101014) : const Color(0xFFFDFDFE),
      raised: dark ? const Color(0xFF1B1B21) : const Color(0xFFF0F0F4),
      line: dark
          ? Color(contrast ? 0x66FFFFFF : 0x1FFFFFFF)
          : Color(contrast ? 0x66000000 : 0x17000000),
      faintLine: dark ? const Color(0x0FFFFFFF) : const Color(0x0C000000),
      ink: dark ? const Color(0xFFF4F4F7) : const Color(0xFF141417),
      dim: dark ? const Color(0xFFC0C0CA) : const Color(0xFF474750),
      faint: dark ? const Color(0xFFA5A5B1) : const Color(0xFF5B5B66),
      accent: accent,
      onAccent: accent.computeLuminance() > 0.45
          ? const Color(0xFF000000)
          : const Color(0xFFFFFFFF),
    );
  }

  final bool dark;
  final AppleThemeData theme;
  final Color page;
  final Color raised;
  final Color line;
  final Color faintLine;
  final Color ink;
  final Color dim;

  /// Third text, still 4.5:1 on [page] and on the tint.
  final Color faint;
  final Color accent;
  final Color onAccent;

  /// Text in the accent colour on the page.
  Color get accentInk => Color.lerp(accent, ink, dark ? 0.4 : 0.24)!;

  Color base(int color) => calendarColors[color % calendarColors.length].$2;

  /// The body of an event card, opaque so that grid lines do not cross it.
  Color fill(int color, {bool strong = false}) => Color.alphaBlend(
    base(
      color,
    ).withValues(alpha: strong ? (dark ? 0.62 : 0.34) : (dark ? 0.26 : 0.16)),
    page,
  );

  /// Text on [fill].
  Color inkOn(int color) => Color.lerp(
    base(color),
    dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
    dark ? 0.62 : 0.52,
  )!;

  TextStyle text(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    double? spacing,
    bool figures = false,
  }) => TextStyle(
    fontFamily: 'Roboto',
    fontSize: size,
    fontWeight: weight,
    // Geist is a variable font: its weight is an axis.
    fontVariations: <FontVariation>[
      FontVariation('wght', weight.value.toDouble()),
    ],
    color: color ?? ink,
    height: height ?? 1.25,
    letterSpacing: spacing ?? (size >= 20 ? -0.022 * size : 0),
    fontFeatures: figures
        ? const <FontFeature>[FontFeature.tabularFigures()]
        : null,
    decoration: TextDecoration.none,
  );
}

bool calm(BuildContext context) => MediaQuery.disableAnimationsOf(context);

Duration motion(BuildContext context, [int milliseconds = 260]) =>
    calm(context) ? Duration.zero : Duration(milliseconds: milliseconds);

/// A soft overshoot, as a spring that is a little underdamped.
const Curve spring = Cubic(0.22, 1.18, 0.36, 1);
const Curve settle = Cubic(0.2, 0.9, 0.2, 1);
