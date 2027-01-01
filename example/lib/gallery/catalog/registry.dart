/// The one list of the catalog: what is said about a component, its live part and, if it has
/// them, its controls.
library;

import '../controls/controls.dart';
import '../demos/bars.dart';
import '../demos/controls.dart';
import '../demos/input.dart';
import '../demos/material.dart';
import '../demos/merge.dart';
import '../demos/overlays.dart';
import '../entry.dart';
import '../playgrounds/button.dart';
import '../playgrounds/merge.dart';
import '../playgrounds/slider.dart';
import '../playgrounds/tab_bar.dart';
import 'info.dart';

export 'info.dart';

/// Components with controls. The others show their [Demo].
final Map<String, ComponentSpec> componentSpecs = <String, ComponentSpec>{
  'button': buttonSpec,
  'slider': sliderSpec,
  'tab-bar': tabBarSpec,
  'merge': mergeSpec,
};

final Map<String, Demo> _demos = <String, Demo>{
  for (final Demo d in <Demo>[
    ...materialEntries,
    ...mergeEntries,
    ...barEntries,
    ...controlEntries,
    ...overlayEntries,
    ...inputEntries,
  ])
    d.slug: d,
};

/// One component of the catalog.
class Component {
  const Component(this.info, this.demo, this.spec);

  final ComponentInfo info;
  final Demo demo;
  final ComponentSpec? spec;

  String get slug => info.slug;

  /// The background its stage starts with.
  String get wallpaper =>
      spec?.wallpaper ??
      switch (info.category) {
        ComponentCategory.material => 'ribbon',
        ComponentCategory.bars => 'arcs',
        ComponentCategory.controls => 'orbits',
        ComponentCategory.overlays => 'grid',
        ComponentCategory.input => 'mercury',
      };
}

/// Every component, in the order of the catalog.
final List<Component> components = <Component>[
  for (final ComponentInfo info in componentInfos)
    Component(info, _demos[info.slug]!, componentSpecs[info.slug]),
];

Component? componentOf(String slug) {
  for (final Component c in components) {
    if (c.slug == slug) return c;
  }
  return null;
}
