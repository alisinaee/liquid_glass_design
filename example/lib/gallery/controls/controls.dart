/// A component described by its properties: from this the page builds the controls, the live
/// component, its code and its variants.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// One property that can be changed.
@immutable
sealed class Control<T extends Object> {
  const Control(this.id, this.label, this.initial);

  final String id;

  /// What it is called in the panel.
  final String label;

  /// Its value before anyone touched it.
  final T initial;
}

/// One of a few, shown as segments, or as chips when there are more than [segmentsUpTo].
class ChoiceControl extends Control<String> {
  const ChoiceControl(
    String id,
    String label, {
    required String initial,
    required this.options,
  }) : super(id, label, initial);

  static const int segmentsUpTo = 3;

  /// Values and their names.
  final Map<String, String> options;
}

/// A number in a range.
class NumberControl extends Control<double> {
  const NumberControl(
    String id,
    String label, {
    required double initial,
    required this.min,
    required this.max,
    this.divisions,
    this.digits = 0,
    this.unit = '',
  }) : super(id, label, initial);

  final double min;
  final double max;
  final int? divisions;

  /// Decimals that are shown and written into the code.
  final int digits;
  final String unit;

  String text(double v) => '${v.toStringAsFixed(digits)}$unit';
}

/// A small whole number, one step at a time.
class CountControl extends Control<double> {
  const CountControl(
    String id,
    String label, {
    required double initial,
    required this.min,
    required this.max,
  }) : super(id, label, initial);

  final double min;
  final double max;
}

/// On or off.
class FlagControl extends Control<bool> {
  const FlagControl(String id, String label, {bool initial = false})
    : super(id, label, initial);
}

/// A colour out of a few; 0 stands for none.
class ColourControl extends Control<int> {
  const ColourControl(
    String id,
    String label, {
    int initial = 0,
    required this.options,
  }) : super(id, label, initial);

  /// ARGB values and their names.
  final Map<int, String> options;
}

/// The values of the controls at one moment.
@immutable
class Values {
  const Values(this.map);

  final Map<String, Object> map;

  double number(String id) => map[id]! as double;
  bool flag(String id) => map[id]! as bool;
  String choice(String id) => map[id]! as String;

  /// `null` where "none" is chosen.
  Color? colour(String id) {
    final int v = map[id]! as int;
    return v == 0 ? null : Color(v);
  }

  Values set(String id, Object value) =>
      Values(<String, Object>{...map, id: value});

  @override
  bool operator ==(Object other) =>
      other is Values && mapEquals(map, other.map);

  @override
  int get hashCode =>
      Object.hashAll(map.entries.map((e) => Object.hash(e.key, e.value)));
}

/// A named set of values.
@immutable
class Variant {
  const Variant(this.name, this.values);

  final String name;

  /// What differs from the defaults.
  final Map<String, Object> values;
}

/// Writes a value. A live component calls it when it is used, so that the panel follows.
typedef SetValue = void Function(String id, Object value);

/// A component with its properties.
@immutable
class ComponentSpec {
  const ComponentSpec({
    required this.controls,
    required this.build,
    required this.code,
    required this.size,
    required this.wallpaper,
    this.variants = const <Variant>[],
    this.calm = false,
    this.night = false,
  });

  final List<Control<Object>> controls;

  /// The live component. It is laid out in [size] and scaled to the stage.
  final Widget Function(BuildContext context, Values values, SetValue set)
  build;

  /// The Dart code of what [build] shows.
  final String Function(Values values) code;
  final Size size;
  final String wallpaper;
  final List<Variant> variants;

  /// Whether the ground under its specimens is only soft colour, for bare text.
  final bool calm;

  /// Whether its specimens are dark on a light page too, as neon needs.
  final bool night;

  Values get defaults => Values(<String, Object>{
    for (final Control<Object> c in controls) c.id: c.initial,
  });

  Values valuesOf(Variant v) =>
      Values(<String, Object>{...defaults.map, ...v.values});
}

/// The values of one component page.
class PlaygroundController extends ValueNotifier<Values> {
  PlaygroundController(this.spec) : super(spec.defaults);

  final ComponentSpec spec;

  void set(String id, Object to) => value = value.set(id, to);

  void apply(Variant v) => value = spec.valuesOf(v);

  void reset() => value = spec.defaults;
}

/// Dart code of one constructor call. Arguments whose value is `null` are left out.
String dartCall(
  String name,
  List<(String, String?)> arguments, {
  String indent = '',
}) {
  final StringBuffer out = StringBuffer('$name(\n');
  for (final (String key, String? value) in arguments) {
    if (value == null) continue;
    // Nested calls come with their own lines.
    final String nested = value.replaceAll('\n', '\n$indent  ');
    out.writeln(key.isEmpty ? '$indent  $nested,' : '$indent  $key: $nested,');
  }
  out.write('$indent)');
  return out.toString();
}

/// A colour as code.
String dartColour(Color c) =>
    'Color(0x${c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()})';
