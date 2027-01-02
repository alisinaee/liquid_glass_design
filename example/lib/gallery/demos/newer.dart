/// The demos of components that show what their playground shows, at its defaults.
library;

import 'package:flutter/material.dart';

import '../controls/controls.dart';
import '../entry.dart';
import '../playgrounds/content.dart';
import '../playgrounds/effects.dart';
import '../playgrounds/pickers.dart';
import '../playgrounds/tilt_neon.dart';

/// [spec] with values of its own, which start at [at].
class _Live extends StatefulWidget {
  const _Live(this.spec, this.at, {this.height});

  final ComponentSpec spec;
  final Map<String, Object> at;
  final double? height;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late Values _values = widget.spec.valuesOf(Variant('', widget.at));

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: Size(
      widget.spec.size.width,
      widget.height ?? widget.spec.size.height,
    ),
    child: widget.spec.build(
      context,
      _values,
      (String id, Object v) => setState(() => _values = _values.set(id, v)),
    ),
  );
}

Demo _demo(
  String slug,
  ComponentSpec spec, {
  double? shotWidth,
  double? stateHeight,
  WidgetBuilder? shot,
  Map<String, Object> at = const <String, Object>{},
  List<(String, Map<String, Object>)> states =
      const <(String, Map<String, Object>)>[],
}) => Demo(
  slug: slug,
  width: spec.size.width,
  height: spec.size.height,
  shotWidth: shotWidth,
  stateHeight: stateHeight,
  shot: shot,
  demo: (BuildContext context) => _Live(spec, at),
  states: <(String, WidgetBuilder)>[
    for (final (String name, Map<String, Object> values) in states)
      (
        name,
        (BuildContext context) => _Live(spec, values, height: stateHeight),
      ),
  ],
);

final List<Demo> newerEntries = <Demo>[
  _demo('tilt', tiltSpec, shot: tiltPicture, shotWidth: 310),
  _demo('neon', neonSpec),
  _demo('glass-effect', glassEffectSpec),
  _demo('concentric', concentricSpec),
  _demo('background-extension', backgroundExtensionSpec),
  _demo('inspector', inspectorSpec),
  _demo(
    'picker',
    pickerSpec,
    at: const <String, Object>{'style': 'wheel', 'count': 5.0},
    states: const <(String, Map<String, Object>)>[
      ('As a menu', <String, Object>{}),
    ],
  ),
  _demo(
    'date-picker',
    datePickerSpec,
    stateHeight: 140,
    states: const <(String, Map<String, Object>)>[
      ('Compact', <String, Object>{'style': 'compact', 'mode': 'dateAndTime'}),
    ],
  ),
  _demo(
    'color-picker',
    colorPickerSpec,
    stateHeight: 140,
    states: const <(String, Map<String, Object>)>[
      ('As a well', <String, Object>{'style': 'compact'}),
    ],
  ),
  _demo('gauge', gaugeSpec),
  _demo('disclosure-group', disclosureSpec),
  _demo('text-editor', textEditorSpec),
  _demo('secure-field', secureFieldSpec),
  _demo('content-unavailable', contentUnavailableSpec),
  _demo('swipe-actions', swipeActionsSpec),
];
