/// Every component of the catalog as plain data: this file imports nothing, so a script can
/// read it, such as the one that writes the sections of the README.
library;

/// A part of the catalog.
enum ComponentCategory {
  material('Material'),
  bars('Bars'),
  controls('Buttons and controls'),
  overlays('Menus and overlays'),
  input('Input and content');

  const ComponentCategory(this.title);

  final String title;
}

/// One row of the property table.
class ComponentProperty {
  const ComponentProperty(this.name, this.type, this.value, this.text);

  final String name;
  final String type;

  /// The default, as code.
  final String value;
  final String text;
}

/// What the catalog says about one component.
class ComponentInfo {
  const ComponentInfo({
    required this.slug,
    required this.name,
    required this.category,
    required this.summary,
    required this.code,
    required this.apple,
    this.properties = const <ComponentProperty>[],
    this.dos = const <String>[],
    this.donts = const <String>[],
  });

  /// Its part of the address.
  final String slug;

  /// The name of the class or function.
  final String name;
  final ComponentCategory category;

  /// One or two sentences.
  final String summary;

  /// A short example to copy.
  final String code;

  /// What Apple calls it.
  final String apple;
  final List<ComponentProperty> properties;
  final List<String> dos;
  final List<String> donts;
}

/// Every component, in the order of the catalog.
const List<ComponentInfo> componentInfos = <ComponentInfo>[
  ComponentInfo(
    slug: 'surface',
    name: 'GlassSurface',
    category: ComponentCategory.material,
    summary:
        'The material itself. It bends, blurs and tints what lies behind it, catches light on '
        'its rim and throws a shadow. Every other piece of the kit is made of it.',
    apple: 'glassEffect(_:in:)',
    code: '''
GlassSurface(
  borderRadius: 40,
  padding: const EdgeInsets.all(24),
  child: const Text('Glass'),
)''',
  ),
  ComponentInfo(
    slug: 'variants',
    name: 'GlassOpticalSpec',
    category: ComponentCategory.material,
    summary:
        'Four looks. Regular for most controls, clear only over rich pictures, frosted where '
        'text must stay calm, droplet as a lens.',
    apple: 'Glass.regular, Glass.clear',
    code: '''
GlassSurface(
  spec: GlassOpticalSpec.iosClear, // or iosRegular, frosted, droplet
  child: const SizedBox(width: 132, height: 72),
)''',
  ),
  ComponentInfo(
    slug: 'tint',
    name: 'Tint',
    category: ComponentCategory.material,
    summary:
        'A colour in the glass: what lies behind still shows through it. Its alpha says how '
        'strong it is. A look can also be darker or lighter.',
    apple: 'Glass.tint(_:)',
    code: '''
GlassSurface(
  tint: const Color(0xFF007AFF).withValues(alpha: 0.75),
  child: const Text('Blue'),
)

// Only darker or lighter, from -1 to 1:
GlassSurface(spec: AppleTheme.of(context).glass.copyWith(tint: 0.35), child: child)''',
  ),
  ComponentInfo(
    slug: 'corners',
    name: 'SuperellipseBorder',
    category: ComponentCategory.material,
    summary: 'Continuous corners: the curve starts early and never kinks.',
    apple: 'RoundedRectangle(style: .continuous)',
    code: '''
Container(
  decoration: const ShapeDecoration(
    color: Color(0x14FFFFFF),
    shape: SuperellipseBorder(radius: 36),
  ),
)''',
  ),
  ComponentInfo(
    slug: 'springs',
    name: 'GlassSpring',
    category: ComponentCategory.material,
    summary:
        'Movement is made of damped springs, the same at every frame rate. Glass can be pulled '
        'like jelly. Less damping swings past the end before it settles.',
    apple: 'Spring, .spring(response:dampingFraction:)',
    code: '''
// Glass that can be pulled:
GlassSurface(draggable: true, stretch: 1.6, child: const Text('Pull me'));

// A spring for your own motion:
controller.animateWith(
  GlassSpring(start: controller.value, end: 1, dampingRatio: 0.8),
);''',
  ),
  ComponentInfo(
    slug: 'layer-group',
    name: 'GlassLayerGroup',
    category: ComponentCategory.material,
    summary:
        'Pieces that belong together share one light and one copy of the screen, and their '
        'shadows never fall on each other.',
    apple: 'GlassEffectContainer',
    code: '''
GlassLayerGroup(
  child: Row(
    children: const [
      GlassSurface(child: Text('One')),
      SizedBox(width: 10),
      GlassSurface(child: Text('Two')),
    ],
  ),
)''',
  ),
  ComponentInfo(
    slug: 'merge',
    name: 'GlassMerge',
    category: ComponentCategory.material,
    summary:
        'Glass that comes closer than the spacing flows into one shape, with one rim and one '
        'shadow. Pull the lone drop into the others.',
    apple: 'GlassEffectContainer, glassEffectUnion',
    code: '''
GlassMerge(
  spacing: 28, // closer than this, glass flows together
  child: Row(
    children: const [
      GlassSurface(child: Text('One')),
      SizedBox(width: 10),
      GlassSurface(draggable: true, child: Text('Two')),
    ],
  ),
)

// One shape, however far apart:
GlassSurface(glassUnion: 'zoom', child: minus)
GlassSurface(glassUnion: 'zoom', child: plus)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'spacing',
        'double',
        '20',
        'Glass that is closer than this flows together.',
      ),
      ComponentProperty(
        'spec',
        'GlassOpticalSpec?',
        'null',
        'The one look of the merged glass.',
      ),
      ComponentProperty(
        'tint',
        'Color?',
        'null',
        'The colour of pieces without their own.',
      ),
      ComponentProperty(
        'thickness',
        'double?',
        'null',
        'The size its thickness goes by.',
      ),
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'The widgets with the glass.',
      ),
    ],
    dos: <String>[
      'Merge pieces that belong to one task.',
      'Give pieces a glassId, so that they morph and do not jump.',
      'Keep a scroll view around it, not inside.',
    ],
    donts: <String>[
      'Merge more than 12 pieces.',
      'Merge things that mean different things.',
      'Give each piece its own look: the merge has one.',
    ],
  ),
  ComponentInfo(
    slug: 'morph',
    name: 'Morphing',
    category: ComponentCategory.material,
    summary:
        'Glass that appears in a GlassMerge grows out of its neighbour and melts back into it. '
        'Press the button.',
    apple: 'glassEffectID, GlassEffectTransition',
    code: '''
GlassMerge(
  spacing: 24,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (open)
        const GlassSurface(glassId: 'photo', child: Icon(Icons.photo)),
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)''',
  ),
  ComponentInfo(
    slug: 'light',
    name: 'GlassLight',
    category: ComponentCategory.material,
    summary: 'The light on the rim can come from anywhere, and can go round.',
    apple: 'None: the system lights its glass itself',
    code: '''
final light = GlassLight(angleDegrees: 325, spin: 45); // keep it in a State

GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Moving light')),
)''',
  ),
  ComponentInfo(
    slug: 'scene',
    name: 'GlassScene',
    category: ComponentCategory.material,
    summary:
        'On the web and with Skia, glass bends what is given to it as the background of a '
        'scene. With Impeller it reads the live screen.',
    apple: 'None: Apple platforms read the live screen',
    code: '''
GlassScene(
  background: Image.asset('assets/sea.webp', fit: BoxFit.cover),
  child: const Center(child: GlassSurface(child: Text('Hello'))),
)''',
  ),
  ComponentInfo(
    slug: 'navigation-bar',
    name: 'GlassNavigationBar',
    category: ComponentCategory.bars,
    summary: 'A title between a way back and the actions of the screen.',
    apple: 'NavigationStack toolbar',
    code: '''
GlassNavigationBar(
  title: const Text('Library'),
  leading: IconButton(onPressed: back, icon: const Icon(Icons.arrow_back)),
  trailing: IconButton(onPressed: more, icon: const Icon(Icons.more_horiz)),
)''',
  ),
  ComponentInfo(
    slug: 'sliver-navigation-bar',
    name: 'SliverGlassNavigationBar',
    category: ComponentCategory.bars,
    summary:
        'A large title that becomes a small one as the content scrolls under the bar.',
    apple: '.navigationBarTitleDisplayMode(.large)',
    code: '''
CustomScrollView(
  slivers: [
    const SliverGlassNavigationBar(title: Text('Inbox')),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message \$i'),
    ),
  ],
)''',
  ),
  ComponentInfo(
    slug: 'tab-bar',
    name: 'GlassTabBar',
    category: ComponentCategory.bars,
    summary:
        'A floating capsule of tabs with its own search button. It can shrink to the current '
        'tab while content scrolls, with an accessory such as a mini player beside it.',
    apple: 'TabView, tabBarMinimizeBehavior',
    code: '''
GlassTabBar(
  items: const [
    GlassTabItem(label: 'Home', icon: Icon(Icons.home)),
    GlassTabItem(label: 'Library', icon: Icon(Icons.library_music)),
  ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  minimized: scrollingDown,
  accessory: const Text('Morning light'),
  searchIcon: const Icon(Icons.search),
  onSearchTap: openSearch,
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'items',
        'List<GlassTabItem>',
        'required',
        'Two to five tabs.',
      ),
      ComponentProperty('currentIndex', 'int', 'required', 'The chosen tab.'),
      ComponentProperty(
        'onTap',
        'ValueChanged<int>',
        'required',
        'Called with the tapped tab.',
      ),
      ComponentProperty(
        'searchIcon',
        'Widget?',
        'null',
        'Adds a round search button beside the bar.',
      ),
      ComponentProperty(
        'onSearchTap',
        'VoidCallback?',
        'null',
        'What the search button does.',
      ),
      ComponentProperty(
        'minimized',
        'bool',
        'false',
        'Shrinks to the current tab.',
      ),
      ComponentProperty(
        'minimizeProgress',
        'double?',
        'null',
        'The same, as far as a scroll position says.',
      ),
      ComponentProperty(
        'accessory',
        'Widget?',
        'null',
        'A slim pane such as a mini player.',
      ),
      ComponentProperty(
        'maxWidth',
        'double',
        '520',
        'The widest the bar grows.',
      ),
    ],
    dos: <String>[
      'Use tabs for the main places of an app.',
      'Let it shrink while content scrolls down.',
      'Float it over content, so that the glass has something to show.',
    ],
    donts: <String>[
      'Put actions into tabs; that is a toolbar.',
      'Use more than five tabs.',
      'Lay it on a solid bar.',
    ],
  ),
  ComponentInfo(
    slug: 'toolbar',
    name: 'GlassToolbar',
    category: ComponentCategory.bars,
    summary: 'Actions in groups of glass, set apart by spacers.',
    apple: 'ToolbarItemGroup, ToolbarSpacer',
    code: '''
GlassToolbar(
  children: [
    GlassToolbarGroup([
      GlassToolbarItem(
        onPressed: back,
        icon: const Icon(Icons.arrow_back),
        semanticsLabel: 'Back',
      ),
    ]),
    const GlassToolbarSpacer.flexible(),
    GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done')]),
  ],
)''',
  ),
  ComponentInfo(
    slug: 'button-group',
    name: 'GlassButtonGroup',
    category: ComponentCategory.bars,
    summary: 'Related actions on one capsule, lying or standing.',
    apple: 'ControlGroup',
    code: '''
GlassButtonGroup(
  items: [
    GlassToolbarItem(
      onPressed: bold,
      icon: const Icon(Icons.format_bold),
      semanticsLabel: 'Bold',
    ),
    GlassToolbarItem(
      onPressed: italic,
      icon: const Icon(Icons.format_italic),
      semanticsLabel: 'Italic',
    ),
  ],
)''',
  ),
  ComponentInfo(
    slug: 'sidebar',
    name: 'GlassSidebar',
    category: ComponentCategory.bars,
    summary: 'A pane of navigation at the side that can be put away.',
    apple: 'NavigationSplitView sidebar',
    code: '''
GlassSidebar(
  width: 220,
  collapsed: hidden,
  child: Column(children: rows),
)''',
  ),
  ComponentInfo(
    slug: 'split-view',
    name: 'GlassSplitView',
    category: ComponentCategory.bars,
    summary: 'A glass sidebar beside the content it chooses.',
    apple: 'NavigationSplitView',
    code: '''
GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarCollapsed: hidden,
)''',
  ),
  ComponentInfo(
    slug: 'scroll-edge',
    name: 'GlassScrollEdge',
    category: ComponentCategory.bars,
    summary:
        'Content fades out where it runs under a floating bar, with no hard line.',
    apple: 'scrollEdgeEffectStyle(_:for:)',
    code: '''
GlassScrollEdge(
  top: 80,
  bottom: 96,
  child: ListView(children: rows),
)''',
  ),
  ComponentInfo(
    slug: 'button',
    name: 'GlassButton',
    category: ComponentCategory.controls,
    summary:
        'Four weights of button. One prominent button for the main action of a screen.',
    apple: 'Button with .buttonStyle(.glass)',
    code: '''
GlassButton(
  variant: GlassButtonVariant.prominent,
  onPressed: save,
  child: const Text('Save'),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'onPressed',
        'VoidCallback?',
        'required',
        'What a tap does. With null the button is disabled.',
      ),
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'The label or the icon.',
      ),
      ComponentProperty(
        'variant',
        'GlassButtonVariant',
        'regular',
        'prominent, regular, tinted or icon.',
      ),
      ComponentProperty(
        'accentColor',
        'Color?',
        'null',
        'The colour of prominent and tinted buttons.',
      ),
      ComponentProperty(
        'borderRadius',
        'double?',
        'null',
        'Corner radius; a capsule without it.',
      ),
      ComponentProperty(
        'padding',
        'EdgeInsetsGeometry?',
        'null',
        'Space around the child.',
      ),
      ComponentProperty(
        'spec',
        'GlassOpticalSpec?',
        'null',
        'The look of the glass.',
      ),
      ComponentProperty(
        'semanticsLabel',
        'String?',
        'null',
        'What a screen reader says; needed for icon buttons.',
      ),
    ],
    dos: <String>[
      'One prominent button for the main action of a screen.',
      'Give every icon button a semantics label.',
      'Keep labels to one or two words that say what happens.',
    ],
    donts: <String>[
      'Put two prominent buttons side by side.',
      'Lay a glass button on a glass pane; use GlassPressable there.',
      'Fade a button with Opacity: it loses what lies behind it.',
    ],
  ),
  ComponentInfo(
    slug: 'chip',
    name: 'GlassChip',
    category: ComponentCategory.controls,
    summary: 'A small capsule to filter, choose or remove.',
    apple: 'Toggle with .toggleStyle(.button)',
    code: '''
GlassChip(
  label: 'Music',
  selected: music,
  onPressed: () => setState(() => music = !music),
)''',
  ),
  ComponentInfo(
    slug: 'segmented-control',
    name: 'GlassSegmentedControl',
    category: ComponentCategory.controls,
    summary: 'One of a few views, with a pill that slides to it.',
    apple: 'Picker with .pickerStyle(.segmented)',
    code: '''
GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
)''',
  ),
  ComponentInfo(
    slug: 'slider',
    name: 'GlassSlider',
    category: ComponentCategory.controls,
    summary: 'A value along a track.',
    apple: 'Slider',
    code: '''
GlassSlider(
  value: volume,
  onChanged: (v) => setState(() => volume = v),
  semanticsLabel: 'Volume',
)''',
    properties: <ComponentProperty>[
      ComponentProperty('value', 'double', 'required', 'Where the thumb is.'),
      ComponentProperty(
        'onChanged',
        'ValueChanged<double>?',
        'required',
        'Called while it moves. With null the slider is disabled.',
      ),
      ComponentProperty('min', 'double', '0.0', 'The value at the start.'),
      ComponentProperty('max', 'double', '1.0', 'The value at the end.'),
      ComponentProperty(
        'divisions',
        'int?',
        'null',
        'Number of steps; smooth without it.',
      ),
      ComponentProperty(
        'activeColor',
        'Color?',
        'null',
        'The colour of the filled part.',
      ),
      ComponentProperty(
        'semanticsLabel',
        'String?',
        'null',
        'What the value is, for screen readers.',
      ),
    ],
    dos: <String>[
      'Use it where the result shows at once.',
      'Name what it changes, and show the number when it matters.',
    ],
    donts: <String>[
      'Use it for an exact number; a stepper or a field is better.',
      'Squeeze it: it needs a finger’s height and some length.',
    ],
  ),
  ComponentInfo(
    slug: 'switch',
    name: 'GlassSwitch',
    category: ComponentCategory.controls,
    summary: 'On or off, at once.',
    apple: 'Toggle',
    code: '''
GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  semanticsLabel: 'Wi-Fi',
)''',
  ),
  ComponentInfo(
    slug: 'stepper',
    name: 'GlassStepper',
    category: ComponentCategory.controls,
    summary: 'One step down or up.',
    apple: 'Stepper',
    code: '''
GlassStepper(
  value: guests,
  max: 8,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)''',
  ),
  ComponentInfo(
    slug: 'page-control',
    name: 'GlassPageControl',
    category: ComponentCategory.controls,
    summary: 'Which of a few pages is shown. Tap either half to move.',
    apple: 'UIPageControl',
    code: '''
GlassPageControl(
  count: 5,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
)''',
  ),
  ComponentInfo(
    slug: 'progress',
    name: 'GlassProgress',
    category: ComponentCategory.controls,
    summary: 'A bar or a ring, for a known share or an unknown wait.',
    apple: 'ProgressView',
    code: '''
const GlassProgress.linear(value: 0.65)
const GlassProgress.circular() // unknown wait''',
  ),
  ComponentInfo(
    slug: 'badge',
    name: 'GlassBadge',
    category: ComponentCategory.controls,
    summary: 'A count, a word or a dot on the corner of something.',
    apple: '.badge(_:)',
    code: '''
GlassBadge(
  count: 3,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)''',
  ),
  ComponentInfo(
    slug: 'menu-button',
    name: 'GlassMenuButton',
    category: ComponentCategory.overlays,
    summary: 'A button that opens its menu right beside itself.',
    apple: 'Menu',
    code: '''
GlassMenuButton(
  semanticsLabel: 'More actions',
  items: [
    GlassMenuItem(label: 'Copy', onSelected: copy),
    GlassMenuItem(label: 'Delete', destructive: true, onSelected: delete),
  ],
  child: const Icon(Icons.more_horiz),
)''',
  ),
  ComponentInfo(
    slug: 'context-menu',
    name: 'GlassContextMenu',
    category: ComponentCategory.overlays,
    summary: 'The panel of a menu, to place where you need it.',
    apple: '.contextMenu',
    code: '''
GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
  ],
)''',
  ),
  ComponentInfo(
    slug: 'popover',
    name: 'GlassPopover',
    category: ComponentCategory.overlays,
    summary: 'A small pane of detail next to what it explains.',
    apple: '.popover(isPresented:)',
    code: '''
Builder(
  // The popover opens beside the widget of this context.
  builder: (context) => GlassButton(
    onPressed: () => showGlassPopover<void>(
      context: context,
      builder: (context) => const Text('48 of 64 GB are used.'),
    ),
    child: const Text('Storage'),
  ),
)

// The panel by itself, placed by your app:
const GlassPopover(child: Text('48 of 64 GB are used.'))''',
  ),
  ComponentInfo(
    slug: 'sheet',
    name: 'showGlassSheet',
    category: ComponentCategory.overlays,
    summary: 'From the bottom on a phone, in the middle on a wide screen.',
    apple: '.sheet with presentationDetents',
    code: '''
showGlassSheet<void>(
  context: context,
  builder: (context) => const PlaylistPicker(),
);''',
  ),
  ComponentInfo(
    slug: 'alert',
    name: 'showGlassAlert',
    category: ComponentCategory.overlays,
    summary: 'A question that must be answered before going on.',
    apple: '.alert',
    code: '''
final bool? allow = await showGlassAlert<bool>(
  context: context,
  title: 'Allow notifications?',
  actions: const [
    GlassAlertAction(
      label: 'Cancel',
      value: false,
      role: GlassActionRole.cancel,
    ),
    GlassAlertAction(label: 'Allow', value: true, isDefault: true),
  ],
);''',
  ),
  ComponentInfo(
    slug: 'action-sheet',
    name: 'showGlassActionSheet',
    category: ComponentCategory.overlays,
    summary: 'Choices about one thing, with a way out.',
    apple: '.confirmationDialog',
    code: '''
showGlassActionSheet<void>(
  context: context,
  title: 'This photo',
  actions: [
    GlassAlertAction(label: 'Duplicate', onPressed: duplicate),
    GlassAlertAction(
      label: 'Delete photo',
      role: GlassActionRole.destructive,
      onPressed: delete,
    ),
  ],
);''',
  ),
  ComponentInfo(
    slug: 'toast',
    name: 'showGlassToast',
    category: ComponentCategory.overlays,
    summary: 'A short note at the top that goes away by itself.',
    apple: 'None: a notice of the app’s own',
    code: '''
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
);''',
  ),
  ComponentInfo(
    slug: 'search-bar',
    name: 'GlassSearchBar',
    category: ComponentCategory.input,
    summary: 'A capsule to search in, with a button to clear it.',
    apple: '.searchable',
    code: '''
GlassSearchBar(
  placeholder: 'Search songs',
  onChanged: (query) => setState(() => this.query = query),
)''',
  ),
  ComponentInfo(
    slug: 'text-field',
    name: 'GlassTextField',
    category: ComponentCategory.input,
    summary: 'A line of text, with an icon, a hint and an error.',
    apple: 'TextField',
    code: '''
GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  errorText: valid ? null : 'Enter an email address.',
)''',
  ),
  ComponentInfo(
    slug: 'card',
    name: 'GlassCard',
    category: ComponentCategory.input,
    summary:
        'A pane for a piece of content that floats above the rest, and can be pressed.',
    apple: 'GroupBox on a glassEffect',
    code: '''
GlassCard(
  onPressed: open,
  child: const Text('Sunset'),
)''',
  ),
  ComponentInfo(
    slug: 'list',
    name: 'GlassListSection',
    category: ComponentCategory.input,
    summary: 'Rows on one pane of glass, with a header and a footer.',
    apple: 'List with .listStyle(.insetGrouped)',
    code: '''
GlassListSection(
  header: 'Network',
  children: [
    GlassListTile(
      title: 'Bluetooth',
      leading: const Icon(Icons.bluetooth),
      trailing: const Text('On'),
      showChevron: true,
      onTap: openBluetooth,
    ),
  ],
)''',
  ),
];
