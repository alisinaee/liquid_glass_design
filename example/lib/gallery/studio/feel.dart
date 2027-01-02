/// Five big sliders that say what the glass feels like. Each drives several values of the
/// spec together and is read back from the one that shows it best, so that it stays in step
/// with a look and with the history.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'state.dart';

@immutable
class Feel {
  const Feel(this.label, this.help, this.keys, this._read, this._write);

  final String label;
  final String help;

  /// The names of the values it drives.
  final List<String> keys;
  final double Function(GlassOpticalSpec s) _read;
  final Map<String, double> Function(double t) _write;

  /// From 0 to 100, as [spec] is.
  double of(GlassOpticalSpec spec) =>
      (_read(spec).clamp(0.0, 1.0) * 100).roundToDouble();

  /// [spec] with this feel at [to], from 0 to 100.
  GlassOpticalSpec apply(GlassOpticalSpec spec, double to) {
    final Map<String, double> values = _write(to.clamp(0, 100) / 100);
    for (final MapEntry<String, double> e in values.entries) {
      final SpecParam p = specParam(e.key);
      spec = p.put(spec, p.round(e.value));
    }
    return spec;
  }

  /// [spec] with its values of this feel as they are in [base].
  GlassOpticalSpec restore(GlassOpticalSpec spec, GlassOpticalSpec base) {
    for (final String key in keys) {
      final SpecParam p = specParam(key);
      spec = p.put(spec, p.get(base));
    }
    return spec;
  }

  bool changed(GlassOpticalSpec spec, GlassOpticalSpec base) =>
      keys.any((String key) {
        final SpecParam p = specParam(key);
        return !p.same(p.get(spec), p.get(base));
      });
}

final List<Feel> feels = <Feel>[
  Feel(
    'Clarity',
    'From milky blur to perfectly clear.',
    const <String>['blurSigma', 'rimBlurSigma'],
    (GlassOpticalSpec s) => 1 - math.sqrt(s.blurSigma / 40),
    (double t) {
      final double blur = 40 * (1 - t) * (1 - t);
      return <String, double>{'blurSigma': blur, 'rimBlurSigma': blur * 0.3};
    },
  ),
  Feel(
    'Refraction',
    'How hard the edge bends what is behind.',
    const <String>['edgeBend', 'edgeWidth'],
    (GlassOpticalSpec s) => s.edgeBend / 200,
    (double t) => <String, double>{
      'edgeBend': 200 * t,
      'edgeWidth': 16 + 120 * t,
    },
  ),
  Feel(
    'Depth',
    'From a flat pane to a fat drop that casts a shadow.',
    const <String>[
      'bulge',
      'dome',
      'shadowOpacity',
      'shadowSize',
      'shadowOffsetY',
    ],
    (GlassOpticalSpec s) => s.bulge / 0.9,
    (double t) => <String, double>{
      'bulge': 0.9 * t,
      'dome': 2 + 1.2 * t,
      'shadowOpacity': 0.15 + 0.6 * t,
      'shadowSize': 40 + 110 * t,
      'shadowOffsetY': 12 + 70 * t,
    },
  ),
  Feel(
    'Colour split',
    'How far the edge takes light apart, like a prism.',
    const <String>['prism', 'split'],
    (GlassOpticalSpec s) => s.split > 0 ? 0.5 + s.split / 2 : s.prism / 2,
    (double t) => <String, double>{
      'prism': math.min(1, 2 * t),
      'split': math.max(0, 2 * t - 1),
    },
  ),
  Feel(
    'Light',
    'Brightness of the rim and the shine on the bevel.',
    const <String>['rimStrength', 'gloss', 'lightFar'],
    (GlassOpticalSpec s) => s.rimStrength / 2,
    (double t) => <String, double>{
      'rimStrength': 2 * t,
      'gloss': 0.7 * t,
      'lightFar': 0.3 + 0.8 * t,
    },
  ),
];
