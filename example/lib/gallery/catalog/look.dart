/// One of the looks of the studio tried on a component: what it does to the theme of a stage,
/// and what it adds to the code.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../studio/state.dart';

/// [look] with its body no lighter on a dark stage, and no darker on a light one, than the
/// glass of [base], so that text on it reads as well as before.
GlassOpticalSpec lookSpec(Preset look, AppleThemeData base) {
  final bool dark = base.brightness == Brightness.dark;
  final GlassOpticalSpec own = look.spec;
  return own.copyWith(
    tint: dark
        ? math.min(own.tint, base.glass.tint)
        : math.max(own.tint, base.glass.tint),
    contrast: math.min(own.contrast, base.glass.contrast),
  );
}

/// [base] with the glass of [look].
AppleThemeData lookTheme(AppleThemeData base, Preset look) =>
    base.copyWith(glass: lookSpec(look, base));

/// [code] as it is with [look] on a stage of the theme [base].
String lookCode(Preset look, AppleThemeData base, String code) {
  final GlassOpticalSpec spec = lookSpec(look, base);
  final String values = <String>[
    for (final SpecParam p in specParams)
      if (p.name != 'cornerExponent' && !p.same(p.get(spec), p.initial))
        '${p.name}: ${number(p.get(spec), p.digits)},',
  ].join('\n      ');
  final String glass = 'const GlassOpticalSpec(\n      $values\n    )';
  final String body = code.trimRight();
  // Statements cannot be a child: the theme is set above them instead.
  if (body.endsWith(';') || body.contains('return ')) {
    return '// The ${look.name} look: put an AppleTheme with this glass above.\n'
        '// AppleTheme(\n'
        '//   data: AppleTheme.of(context).copyWith(glass: look),\n'
        '//   child: ...,\n'
        '// )\n'
        'const GlassOpticalSpec look = ${glass.replaceAll('\n    ', '\n')};\n\n'
        '$body';
  }
  return '// The ${look.name} look.\n'
      'AppleTheme(\n'
      '  data: AppleTheme.of(context).copyWith(\n'
      '    glass: $glass,\n'
      '  ),\n'
      '  child: ${body.replaceAll('\n', '\n  ')},\n'
      ')';
}

/// The look that is being tried, for what does not take its glass from the theme.
class LookScope extends InheritedWidget {
  const LookScope({super.key, required this.look, required super.child});

  final Preset look;

  static Preset? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LookScope>()?.look;

  @override
  bool updateShouldNotify(LookScope old) => old.look != look;
}
