import 'demos/bars.dart';
import 'demos/controls.dart';
import 'demos/input.dart';
import 'demos/material.dart';
import 'demos/overlays.dart';
import 'entry.dart';

/// Every component, in the order of the start page.
final List<Entry> catalog = <Entry>[
  ...materialEntries,
  ...barEntries,
  ...controlEntries,
  ...overlayEntries,
  ...inputEntries,
];
