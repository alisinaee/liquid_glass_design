/// The demos of components that show what their playground shows, at its defaults.
library;

import 'package:flutter/material.dart';

import '../controls/controls.dart';
import '../entry.dart';
import '../playgrounds/content.dart';
import '../playgrounds/effects.dart';
import '../playgrounds/pickers.dart';

/// [spec] with values of its own, which start at [at].
class _Live extends StatefulWidget {
  const _Live(this.spec, this.at);

  final ComponentSpec spec;
  final Map<String, Object> at;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late Values _values = widget.spec.valuesOf(Variant('', widget.at));

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: widget.spec.size,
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
  Map<String, Object> at = const <String, Object>{},
  List<(String, Map<String, Object>)> states =
      const <(String, Map<String, Object>)>[],
}) => Demo(
  slug: slug,
  width: spec.size.width,
  height: spec.size.height,
  shotWidth: shotWidth,
  demo: (BuildContext context) => _Live(spec, at),
  states: <(String, WidgetBuilder)>[
    for (final (String name, Map<String, Object> values) in states)
      (name, (BuildContext context) => _Live(spec, values)),
  ],
);

final List<Demo> newerEntries = <Demo>[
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
    states: const <(String, Map<String, Object>)>[
      ('Compact', <String, Object>{'style': 'compact', 'mode': 'dateAndTime'}),
    ],
  ),
  _demo(
    'color-picker',
    colorPickerSpec,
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
