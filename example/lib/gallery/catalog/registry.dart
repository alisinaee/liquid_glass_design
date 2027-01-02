/// The one list of the catalog: what is said about a component, its live part and, if it has
/// them, its controls.
library;

import '../controls/controls.dart';
import '../demos/bars.dart';
import '../demos/controls.dart';
import '../demos/input.dart';
import '../demos/material.dart';
import '../demos/merge.dart';
import '../demos/newer.dart';
import '../demos/overlays.dart';
import '../entry.dart';
import '../playgrounds/bars.dart';
import '../playgrounds/button.dart';
import '../playgrounds/content.dart';
import '../playgrounds/controls.dart';
import '../playgrounds/effects.dart';
import '../playgrounds/input.dart';
import '../playgrounds/material.dart';
import '../playgrounds/merge.dart';
import '../playgrounds/motion.dart';
import '../playgrounds/overlays.dart';
import '../playgrounds/pickers.dart';
import '../playgrounds/slider.dart';
import '../playgrounds/tab_bar.dart';
import '../playgrounds/tilt_neon.dart';
import 'info.dart';

export 'info.dart';

/// The live stage and the controls of every component, by its address.
final Map<String, ComponentSpec> componentSpecs = <String, ComponentSpec>{
  'surface': surfaceSpec,
  'tilt': tiltSpec,
  'neon': neonSpec,
  'glass-effect': glassEffectSpec,
  'concentric': concentricSpec,
  'background-extension': backgroundExtensionSpec,
  'inspector': inspectorSpec,
  'picker': pickerSpec,
  'date-picker': datePickerSpec,
  'color-picker': colorPickerSpec,
  'gauge': gaugeSpec,
  'disclosure-group': disclosureSpec,
  'text-editor': textEditorSpec,
  'secure-field': secureFieldSpec,
  'content-unavailable': contentUnavailableSpec,
  'swipe-actions': swipeActionsSpec,
  'variants': variantsSpec,
  'tint': tintSpec,
  'corners': cornersSpec,
  'springs': springsSpec,
  'layer-group': layerGroupSpec,
  'merge': mergeSpec,
  'morph': morphSpec,
  'light': lightSpec,
  'scene': sceneSpec,
  'navigation-bar': navigationBarSpec,
  'sliver-navigation-bar': sliverBarSpec,
  'tab-bar': tabBarSpec,
  'toolbar': toolbarSpec,
  'button-group': buttonGroupSpec,
  'sidebar': sidebarSpec,
  'split-view': splitViewSpec,
  'scroll-edge': scrollEdgeSpec,
  'button': buttonSpec,
  'chip': chipSpec,
  'segmented-control': segmentedSpec,
  'slider': sliderSpec,
  'switch': switchSpec,
  'stepper': stepperSpec,
  'page-control': pageControlSpec,
  'progress': progressSpec,
  'badge': badgeSpec,
  'menu-button': menuButtonSpec,
  'context-menu': contextMenuSpec,
  'popover': popoverSpec,
  'sheet': sheetSpec,
  'alert': alertSpec,
  'action-sheet': actionSheetSpec,
  'toast': toastSpec,
  'search-bar': searchBarSpec,
  'text-field': textFieldSpec,
  'card': cardSpec,
  'list': listSpec,
};

final Map<String, Demo> _demos = <String, Demo>{
  for (final Demo d in <Demo>[
    ...materialEntries,
    ...mergeEntries,
    ...barEntries,
    ...controlEntries,
    ...overlayEntries,
    ...inputEntries,
    ...newerEntries,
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
