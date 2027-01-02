/// The parts of the catalog, named and ordered as Apple's Human Interface Guidelines order
/// theirs. To add a component, write its address into one part; without that it stands at
/// the end of the part of its [ComponentCategory].
library;

import 'registry.dart';

enum CatalogSection {
  foundations(
    'Foundations',
    'The material itself: tint, shapes, light, motion and how pieces merge.',
    <String>[
      'surface',
      'variants',
      'tint',
      'corners',
      'light',
      'springs',
      'merge',
      'morph',
      'layer-group',
      'scene',
    ],
  ),
  layout('Layout and organisation', 'What holds content together.', <String>[
    'list',
    'card',
    'split-view',
  ]),
  actions(
    'Menus and actions',
    'What does something when it is pressed.',
    <String>[
      'button',
      'button-group',
      'menu-button',
      'context-menu',
      'toolbar',
    ],
  ),
  navigation(
    'Navigation and search',
    'How people move between places and find things.',
    <String>[
      'navigation-bar',
      'sliver-navigation-bar',
      'tab-bar',
      'sidebar',
      'search-bar',
    ],
  ),
  presentation(
    'Presentation',
    'What comes over the screen, and how content leaves it.',
    <String>[
      'sheet',
      'alert',
      'action-sheet',
      'popover',
      'toast',
      'page-control',
      'scroll-edge',
    ],
  ),
  input('Selection and input', 'How people choose and write.', <String>[
    'switch',
    'slider',
    'stepper',
    'segmented-control',
    'text-field',
    'chip',
  ]),
  status('Status', 'What is going on, at a glance.', <String>[
    'progress',
    'badge',
  ]);

  const CatalogSection(this.title, this.note, this.slugs);

  final String title;

  /// One line that says what is in it.
  final String note;
  final List<String> slugs;

  /// Its components, in the order written here.
  List<Component> get components => _all[this]!;
}

const Map<ComponentCategory, CatalogSection> _fallback =
    <ComponentCategory, CatalogSection>{
      ComponentCategory.material: CatalogSection.foundations,
      ComponentCategory.bars: CatalogSection.navigation,
      ComponentCategory.controls: CatalogSection.input,
      ComponentCategory.overlays: CatalogSection.presentation,
      ComponentCategory.input: CatalogSection.input,
    };

/// The part that [component] stands in.
CatalogSection sectionOf(Component component) =>
    CatalogSection.values.firstWhere(
      (CatalogSection s) => s.slugs.contains(component.slug),
      orElse: () => _fallback[component.info.category]!,
    );

final Map<CatalogSection, List<Component>> _all =
    <CatalogSection, List<Component>>{
      for (final CatalogSection s in CatalogSection.values)
        s: <Component>[
          for (final String slug in s.slugs) ?componentOf(slug),
          for (final Component c in components)
            if (sectionOf(c) == s && !s.slugs.contains(c.slug)) c,
        ],
    };
