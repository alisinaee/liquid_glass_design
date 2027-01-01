/// The design of the catalog in numbers: colour, type, space, widths and motion. Every page
/// takes them from here.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

/// Colours of the calm shell around the stages.
@immutable
class Shade {
  const Shade._({
    required this.dark,
    required this.page,
    required this.surface,
    required this.raised,
    required this.line,
    required this.ink,
    required this.dim,
    required this.faint,
    required this.accent,
  });

  static const Shade night = Shade._(
    dark: true,
    page: Color(0xFF0A0A0C),
    surface: Color(0xFF121216),
    raised: Color(0xFF1A1A20),
    line: Color(0x14FFFFFF),
    ink: Color(0xFFF5F5F7),
    dim: Color(0xFF9898A6),
    faint: Color(0xFF80808E),
    accent: Color(0xFF3B82F6),
  );

  static const Shade day = Shade._(
    dark: false,
    page: Color(0xFFF5F5F7),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFEBEBF0),
    line: Color(0x14000000),
    ink: Color(0xFF0A0A0C),
    dim: Color(0xFF52525E),
    faint: Color(0xFF6B6B77),
    accent: Color(0xFF2563EB),
  );

  static Shade of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? night : day;

  final bool dark;
  final Color page;

  /// A solid pane: code, tables and captions. Never glass.
  final Color surface;

  /// Hairline borders.
  final Color line;
  final Color ink;

  /// A pane on [surface].
  final Color raised;

  /// Secondary and third text, both 4.5:1 on [page].
  final Color dim;
  final Color faint;

  /// The one accent.
  final Color accent;
}

/// The family of the text, see `pubspec.yaml`.
const String textFamily = 'Roboto';

/// The family of code.
const String codeFamily = 'RobotoMono';

/// A text style of the variable font: [weight] also sets its axis.
TextStyle type(
  double size, {
  int weight = 400,
  Color? color,
  double height = 1.5,
  double? spacing,
  String family = textFamily,
}) => TextStyle(
  fontFamily: family,
  fontSize: size,
  fontWeight: FontWeight.values[(weight ~/ 100 - 1).clamp(0, 8)],
  fontVariations: family == textFamily
      ? <FontVariation>[FontVariation('wght', weight.toDouble())]
      : null,
  color: color,
  height: height,
  letterSpacing: spacing ?? (size >= 28 ? -size * 0.025 : 0),
);

/// The type scale. Sizes that depend on the width of the screen take a [Screen].
abstract final class Type {
  static TextStyle display(Screen s, Color c) => type(
    s.phone ? 40 : 64,
    weight: 700,
    color: c,
    height: s.phone ? 44 / 40 : 68 / 64,
    spacing: s.phone ? -1.2 : -1.9,
  );
  static TextStyle h1(Screen s, Color c) => type(
    s.phone ? 30 : 36,
    weight: 600,
    color: c,
    height: 42 / 36,
    spacing: -0.9,
  );
  static TextStyle h2(Color c) =>
      type(24, weight: 600, color: c, height: 30 / 24, spacing: -0.48);
  static TextStyle h3(Color c) =>
      type(18, weight: 600, color: c, height: 24 / 18);
  static TextStyle body(Color c) => type(15, color: c, height: 22 / 15);
  static TextStyle ui(Color c, {int weight = 500}) =>
      type(13, weight: weight, color: c, height: 18 / 13);
  static TextStyle over(Color c) =>
      type(11, weight: 600, color: c, height: 14 / 11, spacing: 0.44);
  static TextStyle code(Color c) =>
      type(13, color: c, height: 20 / 13, family: codeFamily);
}

/// Steps of the 8 px grid.
abstract final class Gap {
  static const double xxs = 4;
  static const double xs = 8;
  static const double s = 12;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double huge = 96;
}

/// Corner radii.
abstract final class Round {
  static const double control = 8;
  static const double card = 16;
  static const double stage = 24;
  static const double pill = 999;
}

/// The widths of the layout.
abstract final class Measure {
  static const double sidebar = 240;
  static const double content = 1120;
  static const double column = 760;
  static const double inspector = 320;
  static const double stage = 440;
  static const double phoneStage = 320;

  /// Bars change over the first so many pixels of scrolling.
  static const double barScroll = 72;
}

/// How wide the screen is.
@immutable
class Screen {
  const Screen(this.width, this.height);

  Screen.of(BuildContext context)
    : this(MediaQuery.sizeOf(context).width, MediaQuery.sizeOf(context).height);

  final double width;
  final double height;

  /// One column, a tab bar at the bottom.
  bool get phone => width < 720;

  /// The sidebar is there; no tab bar.
  bool get wide => width >= 1080;

  /// The controls of a component stand beside it.
  bool get side => width >= 1240;

  /// The space at the left and right of the content.
  double get edge => phone ? 16 : (wide ? 32 : 24);
}

/// A spring in the terms of the design: it takes about [response] seconds, [damping] 1 does
/// not overshoot.
@immutable
class Springy {
  const Springy(this.response, this.damping);

  final double response;
  final double damping;

  /// For a value that the hand moves: interrupted, it keeps its speed.
  GlassSpring run(double from, double to, {double velocity = 0}) => GlassSpring(
    start: from,
    end: to,
    velocity: velocity,
    dampingRatio: damping,
    frequency: 1 / response,
  );
}

/// The one motion family of the site. Nothing but a background moves longer than [page].
abstract final class Motion {
  /// Hover, press and toggles.
  static const Springy micro = Springy(0.22, 0.88);

  /// Controls, tabs and sheets.
  static const Springy standard = Springy(0.34, 0.86);

  /// Shared elements and merging glass.
  static const Springy hero = Springy(0.44, 0.82);

  static const Duration quick = Duration(milliseconds: 160);
  static const Duration base = Duration(milliseconds: 280);
  static const Duration page = Duration(milliseconds: 420);

  /// Between the parts of a page that arrives, at most five of them.
  static const Duration stagger = Duration(milliseconds: 35);

  /// The flash of a changed line of code.
  static const Duration flash = Duration(milliseconds: 300);

  static const Curve ease = Curves.easeOutCubic;
  static const Curve move = Cubic(0.2, 0.8, 0.2, 1);

  static bool calm(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration of(BuildContext context, Duration d) =>
      calm(context) ? Duration.zero : d;
}
