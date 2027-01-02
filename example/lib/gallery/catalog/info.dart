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

  /// One short sentence that fits one line.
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
    summary: 'Glass that bends what lies behind it.',
    apple: 'glassEffect(_:in:)',
    code: '''
GlassSurface(
  borderRadius: 40,
  padding: const EdgeInsets.all(24),
  child: const Text('Glass'),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'What lies on the glass.',
      ),
      ComponentProperty(
        'borderRadius',
        'double',
        '38.0',
        'How round the corners look.',
      ),
      ComponentProperty(
        'padding',
        'EdgeInsetsGeometry',
        'EdgeInsets.zero',
        'Space around the child.',
      ),
      ComponentProperty(
        'tint',
        'Color?',
        'null',
        'A colour in the glass; its alpha is the strength.',
      ),
      ComponentProperty(
        'spec',
        'GlassOpticalSpec?',
        'null',
        'The look of the glass.',
      ),
      ComponentProperty(
        'draggable',
        'bool',
        'false',
        'Lets it be pulled like jelly.',
      ),
      ComponentProperty(
        'interactive',
        'bool',
        'false',
        'Hover, focus and press feedback without onPressed.',
      ),
      ComponentProperty(
        'onPressed',
        'VoidCallback?',
        'null',
        'What a tap does.',
      ),
    ],
    dos: <String>[
      'Give it a background with colour and shapes to bend.',
      'Put short, strong text on it.',
    ],
    donts: <String>[
      'Lay glass on glass.',
      'Wrap it in Opacity; use presence instead.',
    ],
  ),
  ComponentInfo(
    slug: 'tilt',
    name: 'GlassTilt',
    category: ComponentCategory.material,
    summary: 'Glass that turns in space.',
    apple: 'No system API',
    code: '''
GlassCard(
  tilt: GlassTilt.card,
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'maxAngle',
        'double',
        '12 * math.pi / 180',
        'Furthest turn, in radians.',
      ),
      ComponentProperty(
        'perspective',
        'double',
        '0.0012',
        'How strongly the far side shrinks.',
      ),
      ComponentProperty('lift', 'double', '0.035', 'Growth under the pointer.'),
      ComponentProperty('press', 'double', '0.035', 'Shrinking while held.'),
      ComponentProperty('glare', 'double', '0.5', 'Strength of the sheen.'),
      ComponentProperty('frequency', 'double', '2.1', 'How fast it follows.'),
      ComponentProperty(
        'dampingRatio',
        'double',
        '0.55',
        'Below 1 it swings past before it rests.',
      ),
      ComponentProperty(
        'device',
        'ValueListenable<Offset>?',
        'null',
        'Tilt from the sensors of the app.',
      ),
      ComponentProperty(
        'GlassDepth.z',
        'double',
        'required',
        'How far a child floats above the face.',
      ),
    ],
    dos: <String>[
      'Use it on a few cards and large buttons that stand alone.',
      'Float only titles and icons with GlassDepth.',
      'Leave room round it: it grows a little.',
    ],
    donts: <String>[
      'Do not tilt bars, menus, lists or text fields.',
      'Do not hide information behind the movement.',
    ],
  ),
  ComponentInfo(
    slug: 'neon',
    name: 'Neon',
    category: ComponentCategory.material,
    summary: 'Tubes of light that glow on the glass.',
    apple: 'No system API',
    code: '''
GlassGlowScope(
  child: Column(
    children: [
      NeonText('Open late', style: const TextStyle(fontSize: 40)),
      NeonIcon(Icons.favorite, semanticLabel: 'Heart'),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)''',
    properties: <ComponentProperty>[
      ComponentProperty('NeonText.text', 'String', 'required', 'The words.'),
      ComponentProperty(
        'NeonText.style',
        'TextStyle?',
        'null',
        'Size and face of the words.',
      ),
      ComponentProperty(
        'NeonText.color',
        'Color',
        'Color(0xFFFF2D95)',
        'The colour of the tube.',
      ),
      ComponentProperty(
        'NeonText.intensity',
        'double',
        '1',
        'How bright it is.',
      ),
      ComponentProperty(
        'NeonText.glow',
        'double?',
        'null',
        'Halo round the tube.',
      ),
      ComponentProperty(
        'NeonText.reach',
        'double',
        '200',
        'How far it lights glass.',
      ),
      ComponentProperty('NeonText.on', 'bool', 'true', 'Switched on or off.'),
      ComponentProperty(
        'NeonText.stutter',
        'bool',
        'true',
        'Flickers as it starts.',
      ),
      ComponentProperty(
        'NeonText.textAlign',
        'TextAlign',
        'TextAlign.start',
        'How lines are set.',
      ),
      ComponentProperty('NeonIcon.icon', 'IconData', 'required', 'The shape.'),
      ComponentProperty(
        'NeonIcon.size',
        'double?',
        'null',
        'The size of the icon.',
      ),
      ComponentProperty(
        'NeonIcon.color',
        'Color',
        'Color(0xFFFF2D95)',
        'The colour of the tube.',
      ),
      ComponentProperty(
        'NeonIcon.intensity',
        'double',
        '1',
        'How bright it is.',
      ),
      ComponentProperty(
        'NeonIcon.glow',
        'double?',
        'null',
        'Halo round the tube.',
      ),
      ComponentProperty(
        'NeonIcon.reach',
        'double',
        '200',
        'How far it lights glass.',
      ),
      ComponentProperty('NeonIcon.on', 'bool', 'true', 'Switched on or off.'),
      ComponentProperty(
        'NeonIcon.stutter',
        'bool',
        'true',
        'Flickers as it starts.',
      ),
      ComponentProperty(
        'NeonIcon.filled',
        'bool',
        'false',
        'Filled, not an outlined tube.',
      ),
      ComponentProperty(
        'NeonIcon.semanticLabel',
        'String?',
        'null',
        'What screen readers say.',
      ),
      ComponentProperty(
        'NeonPath.size',
        'Size',
        'required',
        'The box of the path.',
      ),
      ComponentProperty(
        'NeonPath.path',
        'Path Function(Size size)',
        'required',
        'The line the tube follows.',
      ),
      ComponentProperty(
        'NeonPath.width',
        'double',
        '4',
        'Thickness of the tube.',
      ),
      ComponentProperty(
        'NeonPath.color',
        'Color',
        'Color(0xFFFF2D95)',
        'The colour of the tube.',
      ),
      ComponentProperty(
        'NeonPath.intensity',
        'double',
        '1',
        'How bright it is.',
      ),
      ComponentProperty(
        'NeonPath.glow',
        'double',
        '16',
        'Halo round the tube.',
      ),
      ComponentProperty(
        'NeonPath.reach',
        'double',
        '200',
        'How far it lights glass.',
      ),
      ComponentProperty('NeonPath.on', 'bool', 'true', 'Switched on or off.'),
      ComponentProperty(
        'NeonPath.stutter',
        'bool',
        'true',
        'Flickers as it starts.',
      ),
      ComponentProperty(
        'GlassGlow.color',
        'Color',
        'required',
        'The colour of the light.',
      ),
      ComponentProperty(
        'GlassGlow.intensity',
        'double',
        '1',
        '0 is off, 1 a neon tube.',
      ),
      ComponentProperty(
        'GlassGlow.radius',
        'double',
        '200',
        'How far it reaches.',
      ),
      ComponentProperty(
        'GlassGlow.child',
        'Widget',
        'SizedBox.shrink()',
        'What gives the light.',
      ),
      ComponentProperty(
        'GlassGlowScope.child',
        'Widget',
        'required',
        'The neon and the glass it lights.',
      ),
    ],
    dos: <String>[
      'Put a GlassGlowScope round the neon and the glass.',
      'Keep it for a sign or one accent, on a dark ground.',
      'Give a NeonIcon that means something a semanticLabel.',
    ],
    donts: <String>[
      'Do not light every control.',
      'Do not let colour alone say that something is on.',
    ],
  ),
  ComponentInfo(
    slug: 'glass-effect',
    name: 'GlassEffect',
    category: ComponentCategory.material,
    summary: 'SwiftUI’s glassEffect, by name.',
    apple: 'glassEffect(_:in:), Glass',
    code: '''
const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.tint(const Color(0x660A84FF)).interactive(),
  shape: const GlassShape.roundedRectangle(20),
  padding: const EdgeInsets.all(16),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'What lies on the glass.',
      ),
      ComponentProperty(
        'glass',
        'Glass',
        'Glass.regular',
        'Regular, clear or identity, with tint and interactive.',
      ),
      ComponentProperty(
        'shape',
        'GlassShape',
        'GlassShape.capsule()',
        'Capsule, circle, rounded or concentric.',
      ),
      ComponentProperty(
        'padding',
        'EdgeInsetsGeometry',
        'EdgeInsets.zero',
        'Space between outline and child.',
      ),
      ComponentProperty(
        'id',
        'Object?',
        'null',
        'SwiftUI’s glassEffectID, for morphing.',
      ),
      ComponentProperty(
        'union',
        'Object?',
        'null',
        'Pieces with the same value are one shape.',
      ),
      ComponentProperty(
        'onPressed',
        'VoidCallback?',
        'null',
        'Makes the whole glass a button.',
      ),
    ],
    dos: <String>[
      'Write it like SwiftUI when you port a SwiftUI screen.',
      'Use Glass.identity to turn the effect off without a rebuild.',
    ],
    donts: <String>[
      'Put small text on clear glass over a busy picture.',
      'Nest one glassEffect in another.',
    ],
  ),
  ComponentInfo(
    slug: 'variants',
    name: 'GlassOpticalSpec',
    category: ComponentCategory.material,
    summary: 'Regular, clear, frosted and droplet.',
    apple: 'Glass.regular, Glass.clear',
    code: '''
GlassSurface(
  spec: GlassOpticalSpec.iosClear, // or iosRegular, frosted, droplet
  child: const SizedBox(width: 132, height: 72),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'blurSigma',
        'double',
        '8.5',
        'How strongly the inside is blurred.',
      ),
      ComponentProperty(
        'edgeBend',
        'double',
        '80.0',
        'How far the rim bends the background.',
      ),
      ComponentProperty(
        'tint',
        'double',
        '-0.70',
        'Darker below 0, lighter above, from -1 to 1.',
      ),
      ComponentProperty(
        'rimStrength',
        'double',
        '0.90',
        'Brightness of the light on the rim.',
      ),
      ComponentProperty(
        'prism',
        'double',
        '0.50',
        'Rainbow fringe at the rim.',
      ),
      ComponentProperty('zoom', 'double', '1.0', 'Magnifies what lies behind.'),
      ComponentProperty(
        'shadowOpacity',
        'double',
        '0.80',
        'How dark the shadow is.',
      ),
    ],
    dos: <String>[
      'Use regular for most controls.',
      'Use frosted where text must stay calm.',
    ],
    donts: <String>[
      'Use clear glass over a busy picture with small text.',
      'Mix several looks in one bar.',
    ],
  ),
  ComponentInfo(
    slug: 'tint',
    name: 'Tint',
    category: ComponentCategory.material,
    summary: 'Colour in the glass, still see-through.',
    apple: 'Glass.tint(_:)',
    code: '''
GlassSurface(
  tint: const Color(0xFF007AFF).withValues(alpha: 0.75),
  child: const Text('Blue'),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'tint',
        'Color?',
        'null',
        'A colour in the glass; its alpha is the strength.',
      ),
      ComponentProperty(
        'spec',
        'GlassOpticalSpec?',
        'null',
        'The look of the glass.',
      ),
      ComponentProperty(
        'borderRadius',
        'double',
        '38.0',
        'How round the corners look.',
      ),
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'What lies on the glass.',
      ),
    ],
    dos: <String>[
      'Tint the one thing that matters on a screen.',
      'Check that text on the colour reads well.',
    ],
    donts: <String>[
      'Tint every piece.',
      'Use an opaque colour: then it is no longer glass.',
    ],
  ),
  ComponentInfo(
    slug: 'corners',
    name: 'SuperellipseBorder',
    category: ComponentCategory.material,
    summary: 'Continuous corners that never kink.',
    apple: 'RoundedRectangle(style: .continuous)',
    code: '''
Container(
  decoration: const ShapeDecoration(
    color: Color(0x14FFFFFF),
    shape: SuperellipseBorder(radius: 36),
  ),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'radius',
        'double',
        '38.0',
        'How round the corners look.',
      ),
      ComponentProperty(
        'cornerExponent',
        'double',
        '5.0',
        '2 is a circle arc, 5 is continuous.',
      ),
      ComponentProperty(
        'side',
        'BorderSide',
        'BorderSide.none',
        'The outline.',
      ),
    ],
    dos: <String>[
      'Use the same curve for a shape and the glass on it.',
      'Nest corners with smaller radii inside.',
    ],
    donts: <String>['Mix circular and continuous corners on one screen.'],
  ),
  ComponentInfo(
    slug: 'concentric',
    name: 'GlassConcentricRectangle',
    category: ComponentCategory.material,
    summary: 'Corners that share one centre.',
    apple: 'ConcentricRectangle, containerShape',
    code: '''
const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 240,
    height: 160,
    child: GlassConcentricRectangle(inset: 10, color: Color(0x330A84FF)),
  ),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'inset',
        'double',
        '0',
        'Distance to the edge of the container.',
      ),
      ComponentProperty(
        'minimum',
        'double',
        '0',
        'Smallest corner radius, also without a container.',
      ),
      ComponentProperty('color', 'Color?', 'null', 'The fill of the shape.'),
      ComponentProperty(
        'child',
        'Widget?',
        'null',
        'What lies in it; it is cut to the shape.',
      ),
    ],
    dos: <String>[
      'Nest artwork and buttons in cards with it.',
      'Keep the same inset all around.',
    ],
    donts: <String>['Give inner corners the same radius as the outer ones.'],
  ),
  ComponentInfo(
    slug: 'springs',
    name: 'GlassSpring',
    category: ComponentCategory.material,
    summary: 'Damped springs for all movement.',
    apple: 'Spring, .spring(response:dampingFraction:)',
    code: '''
// Glass that can be pulled:
GlassSurface(draggable: true, stretch: 1.6, child: const Text('Pull me'));

// A spring for your own motion:
controller.animateWith(
  GlassSpring(start: controller.value, end: 1, dampingRatio: 0.8),
);''',
    properties: <ComponentProperty>[
      ComponentProperty('start', 'double', 'required', 'Where it starts.'),
      ComponentProperty('end', 'double', 'required', 'Where it comes to rest.'),
      ComponentProperty(
        'velocity',
        'double',
        '0.0',
        'Its speed at the start, per second.',
      ),
      ComponentProperty(
        'frequency',
        'double',
        '2.4',
        'Swings per second; higher is quicker.',
      ),
      ComponentProperty(
        'dampingRatio',
        'double',
        '1.0',
        'Below 1 it swings past the end.',
      ),
    ],
    dos: <String>[
      'Hand over the speed of the finger when it lets go.',
      'Stop the movement when animations are turned off.',
    ],
    donts: <String>[
      'Bounce things that should feel calm.',
      'Restart from rest when a movement is interrupted.',
    ],
  ),
  ComponentInfo(
    slug: 'layer-group',
    name: 'GlassLayerGroup',
    category: ComponentCategory.material,
    summary: 'One light and one shadow pass for many.',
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
    properties: <ComponentProperty>[
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'The widgets with the glass.',
      ),
      ComponentProperty(
        'light',
        'GlassLight?',
        'null',
        'The light for the whole group.',
      ),
      ComponentProperty(
        'shareBackdrop',
        'bool',
        'true',
        'Reads one copy of the screen for all pieces.',
      ),
      ComponentProperty(
        'tierPolicy',
        'GlassTierPolicy?',
        'null',
        'How the glass picks its renderer.',
      ),
    ],
    dos: <String>[
      'Group pieces that sit on one layer.',
      'Turn shareBackdrop off when other things lie between the pieces.',
    ],
    donts: <String>['Group a whole screen with unrelated layers.'],
  ),
  ComponentInfo(
    slug: 'merge',
    name: 'GlassMerge',
    category: ComponentCategory.material,
    summary: 'Close pieces flow into one shape.',
    apple: 'GlassEffectContainer, glassEffectUnion',
    code: '''
GlassMerge(
  spacing: 28, // closer than this, glass flows together
  child: Row(
    children: const [
      GlassSurface(glassUnion: 'zoom', child: Text('One')),
      SizedBox(width: 10),
      GlassSurface(draggable: true, child: Text('Two')),
    ],
  ),
)''',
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
    summary: 'Glass grows out of its neighbour.',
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
    properties: <ComponentProperty>[
      ComponentProperty(
        'glassId',
        'Object?',
        'null',
        'Who this glass is; the same id morphs.',
      ),
      ComponentProperty(
        'glassTransition',
        'GlassTransition',
        'GlassTransition.matchedGeometry',
        'How it comes and goes.',
      ),
      ComponentProperty(
        'glassUnion',
        'Object?',
        'null',
        'Pieces with the same value are one shape.',
      ),
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'What lies on the glass.',
      ),
    ],
    dos: <String>[
      'Give every piece a glassId.',
      'Grow new pieces beside the button that brings them.',
    ],
    donts: <String>['Morph things that have nothing to do with each other.'],
  ),
  ComponentInfo(
    slug: 'light',
    name: 'GlassLight',
    category: ComponentCategory.material,
    summary: 'Rim light from any side, or going round.',
    apple: 'None: the system lights its glass itself',
    code: '''
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 45);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Moving light')),
);''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'angleDegrees',
        'double',
        '325',
        'Where it comes from, clockwise from above.',
      ),
      ComponentProperty(
        'spin',
        'double',
        '0',
        'Degrees it goes round per second.',
      ),
    ],
    dos: <String>[
      'Keep one light for a group, so that pieces agree.',
      'Keep the GlassLight in a State.',
    ],
    donts: <String>['Spin the light behind text that has to be read for long.'],
  ),
  ComponentInfo(
    slug: 'scene',
    name: 'GlassScene',
    category: ComponentCategory.material,
    summary: 'Gives glass a background to bend.',
    apple: 'None: Apple platforms read the live screen',
    code: '''
GlassScene(
  background: Image.asset('assets/sea.webp', fit: BoxFit.cover),
  child: const Center(child: GlassSurface(child: Text('Hello'))),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'background',
        'Widget',
        'required',
        'What the glass sees and bends.',
      ),
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'What lies over it, glass included.',
      ),
    ],
    dos: <String>[
      'Give it the picture or colours behind your glass.',
      'Keep one scene per screen area.',
    ],
    donts: <String>[
      'Put text that must bend into child; only background bends.',
    ],
  ),
  ComponentInfo(
    slug: 'background-extension',
    name: 'GlassBackgroundExtension',
    category: ComponentCategory.material,
    summary: 'A picture that runs on under the bars.',
    apple: 'backgroundExtensionEffect()',
    code: '''
GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 88),
  child: const ColoredBox(color: Color(0xFF2563EB)),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'The picture. It gets the room less the extent.',
      ),
      ComponentProperty(
        'extent',
        'EdgeInsetsGeometry',
        'required',
        'How far it is carried on at each side.',
      ),
      ComponentProperty(
        'blurSigma',
        'double',
        '18.0',
        'Blur of the mirrored strips.',
      ),
    ],
    dos: <String>[
      'Use it for pictures and gradients behind a sidebar or a bar.',
      'Give it a bounded size.',
    ],
    donts: <String>[
      'Put a widget with a GlobalKey or its own work in it; it is copied.',
    ],
  ),
  ComponentInfo(
    slug: 'navigation-bar',
    name: 'GlassNavigationBar',
    category: ComponentCategory.bars,
    summary: 'A title, a way back and actions.',
    apple: 'NavigationStack toolbar',
    code: '''
GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(
    onPressed: back,
    semanticsLabel: 'Back',
    child: const Icon(Icons.arrow_back),
  ),
  trailing: GlassPressable(
    onPressed: more,
    semanticsLabel: 'More',
    child: const Icon(Icons.more_horiz),
  ),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'title',
        'Widget',
        'required',
        'The name of the screen.',
      ),
      ComponentProperty('leading', 'Widget?', 'null', 'Usually the way back.'),
      ComponentProperty(
        'trailing',
        'Widget?',
        'null',
        'An action of the screen.',
      ),
      ComponentProperty('height', 'double', '56.0', 'Height of the bar.'),
      ComponentProperty('borderRadius', 'double', '22.0', 'Corner radius.'),
      ComponentProperty(
        'padding',
        'EdgeInsetsGeometry',
        'EdgeInsets.symmetric(horizontal: 14.0)',
        'Space inside, left and right.',
      ),
    ],
    dos: <String>[
      'Keep the title short.',
      'Use GlassPressable for its actions.',
    ],
    donts: <String>[
      'Put a GlassButton on it: that is glass on glass.',
      'Crowd it with more than two actions a side.',
    ],
  ),
  ComponentInfo(
    slug: 'sliver-navigation-bar',
    name: 'SliverGlassNavigationBar',
    category: ComponentCategory.bars,
    summary: 'A large title that shrinks on scroll.',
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
    properties: <ComponentProperty>[
      ComponentProperty(
        'title',
        'Widget',
        'required',
        'The name of the screen.',
      ),
      ComponentProperty('leading', 'Widget?', 'null', 'Usually the way back.'),
      ComponentProperty(
        'trailing',
        'Widget?',
        'null',
        'An action of the screen.',
      ),
      ComponentProperty(
        'expandedHeight',
        'double',
        '104.0',
        'Height with the large title.',
      ),
      ComponentProperty(
        'collapsedHeight',
        'double',
        '56.0',
        'Height once scrolled.',
      ),
    ],
    dos: <String>[
      'Use it on the top level of a section.',
      'Let the content scroll under it.',
    ],
    donts: <String>['Use it in a sheet or a small panel.'],
  ),
  ComponentInfo(
    slug: 'tab-bar',
    name: 'GlassTabBar',
    category: ComponentCategory.bars,
    summary: 'Floating tabs with a search button.',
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
        '520.0',
        'The widest the bar grows.',
      ),
      ComponentProperty(
        'search',
        'GlassTabSearch?',
        'null',
        'A search tab that opens into a field.',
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
    summary: 'Actions in separate groups of glass.',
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
    properties: <ComponentProperty>[
      ComponentProperty(
        'children',
        'List<GlassToolbarEntry>',
        'required',
        'Groups and spacers, in order.',
      ),
      ComponentProperty(
        'spec',
        'GlassOpticalSpec?',
        'null',
        'The look of the glass.',
      ),
      ComponentProperty(
        'enableHaptics',
        'bool',
        'true',
        'A tick on selection.',
      ),
    ],
    dos: <String>[
      'Group actions that belong together.',
      'Give every icon a semantics label.',
    ],
    donts: <String>[
      'Use it to switch screens; that is a tab bar.',
      'Fill it with more than five actions.',
    ],
  ),
  ComponentInfo(
    slug: 'button-group',
    name: 'GlassButtonGroup',
    category: ComponentCategory.bars,
    summary: 'Related actions on one capsule.',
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
    properties: <ComponentProperty>[
      ComponentProperty(
        'items',
        'List<GlassToolbarItem>',
        'required',
        'The actions, in order.',
      ),
      ComponentProperty(
        'axis',
        'Axis',
        'Axis.horizontal',
        'Lying or standing.',
      ),
      ComponentProperty(
        'spec',
        'GlassOpticalSpec?',
        'null',
        'The look of the glass.',
      ),
      ComponentProperty(
        'enableHaptics',
        'bool',
        'true',
        'A tick on selection.',
      ),
    ],
    dos: <String>[
      'Use it for actions of one kind.',
      'Give every icon a semantics label.',
    ],
    donts: <String>['Use it to choose one view; that is a segmented control.'],
  ),
  ComponentInfo(
    slug: 'sidebar',
    name: 'GlassSidebar',
    category: ComponentCategory.bars,
    summary: 'Navigation at the side, easy to hide.',
    apple: 'NavigationSplitView sidebar',
    code: '''
GlassSidebar(
  width: 220,
  collapsed: hidden,
  child: Column(children: rows),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'The rows of the sidebar.',
      ),
      ComponentProperty('width', 'double', '250.0', 'Width when shown.'),
      ComponentProperty('collapsed', 'bool', 'false', 'Puts it away.'),
      ComponentProperty(
        'padding',
        'EdgeInsetsGeometry',
        'EdgeInsets.all(14.0)',
        'Space inside.',
      ),
      ComponentProperty('borderRadius', 'double?', 'null', 'Corner radius.'),
    ],
    dos: <String>['Use it on wide screens.', 'Mark the current place.'],
    donts: <String>[
      'Show it on a phone beside the content.',
      'Put glass buttons into it.',
    ],
  ),
  ComponentInfo(
    slug: 'split-view',
    name: 'GlassSplitView',
    category: ComponentCategory.bars,
    summary: 'A glass sidebar beside its content.',
    apple: 'NavigationSplitView',
    code: '''
GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarCollapsed: hidden,
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'sidebar',
        'Widget',
        'required',
        'The list to choose from.',
      ),
      ComponentProperty('detail', 'Widget', 'required', 'What was chosen.'),
      ComponentProperty(
        'sidebarWidth',
        'double',
        '256.0',
        'Width of the sidebar.',
      ),
      ComponentProperty(
        'sidebarCollapsed',
        'bool',
        'false',
        'Puts the sidebar away.',
      ),
      ComponentProperty('gap', 'double', '16.0', 'Space between the two.'),
      ComponentProperty(
        'padding',
        'EdgeInsetsGeometry',
        'EdgeInsets.all(16.0)',
        'Space around both.',
      ),
    ],
    dos: <String>[
      'Give it the whole window.',
      'Collapse the sidebar when there is no room.',
    ],
    donts: <String>['Nest one split view in another.'],
  ),
  ComponentInfo(
    slug: 'inspector',
    name: 'GlassInspector',
    category: ComponentCategory.bars,
    summary: 'Details beside, or as a sheet.',
    apple: 'inspector(isPresented:content:)',
    code: '''
GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  inspector: const Text('Details'),
  child: const Text('Document'),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'isPresented',
        'bool',
        'required',
        'Whether the panel is shown.',
      ),
      ComponentProperty(
        'onDismiss',
        'VoidCallback',
        'required',
        'Called when the user closes it.',
      ),
      ComponentProperty('child', 'Widget', 'required', 'The main content.'),
      ComponentProperty(
        'inspector',
        'Widget',
        'required',
        'Content of the panel.',
      ),
      ComponentProperty('width', 'double', '320.0', 'Width of the column.'),
      ComponentProperty(
        'breakpoint',
        'double',
        '720.0',
        'Below this width it is a sheet.',
      ),
    ],
    dos: <String>[
      'Use it for the properties of what is selected.',
      'Set isPresented to false in onDismiss.',
    ],
    donts: <String>['Put the main task of the screen in it.'],
  ),
  ComponentInfo(
    slug: 'scroll-edge',
    name: 'GlassScrollEdge',
    category: ComponentCategory.bars,
    summary: 'Content fades out under floating bars.',
    apple: 'scrollEdgeEffectStyle(_:for:)',
    code: '''
GlassScrollEdge(
  top: 80,
  bottom: 96,
  child: ListView(children: rows),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'The scrolling content.',
      ),
      ComponentProperty(
        'top',
        'double',
        '0.0',
        'Height of the fade at the top.',
      ),
      ComponentProperty(
        'bottom',
        'double',
        '0.0',
        'Height of the fade at the bottom.',
      ),
      ComponentProperty(
        'color',
        'Color?',
        'null',
        'Fades to this colour; needed with glass in the content.',
      ),
      ComponentProperty(
        'style',
        'GlassScrollEdgeStyle',
        'soft',
        'soft fades, hard draws a line.',
      ),
    ],
    dos: <String>[
      'Match the fade to the height of the bar.',
      'Wrap the scroll view, not the bar.',
    ],
    donts: <String>['Add a hard divider under the bar as well.'],
  ),
  ComponentInfo(
    slug: 'button',
    name: 'GlassButton',
    category: ComponentCategory.controls,
    summary: 'Four weights, from prominent to icon.',
    apple: 'Button with .buttonStyle(.glass)',
    code: '''
GlassButton(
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
      ComponentProperty(
        'controlSize',
        'GlassControlSize',
        'regular',
        'mini to extraLarge.',
      ),
      ComponentProperty(
        'shape',
        'GlassButtonShape',
        'automatic',
        'capsule, roundedRectangle or circle.',
      ),
      ComponentProperty(
        'role',
        'GlassActionRole',
        'normal',
        'destructive draws it in red.',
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
    summary: 'A small capsule to filter or choose.',
    apple: 'Toggle with .toggleStyle(.button)',
    code: '''
GlassChip(
  label: 'Music',
  selected: music,
  onPressed: () => setState(() => music = !music),
)''',
    properties: <ComponentProperty>[
      ComponentProperty('label', 'String', 'required', 'The word on it.'),
      ComponentProperty(
        'icon',
        'Widget?',
        'null',
        'A small glyph before the label.',
      ),
      ComponentProperty('selected', 'bool', 'false', 'Shows it as chosen.'),
      ComponentProperty(
        'onPressed',
        'VoidCallback?',
        'null',
        'What a tap does.',
      ),
      ComponentProperty(
        'onDeleted',
        'VoidCallback?',
        'null',
        'Adds a button that removes it.',
      ),
      ComponentProperty(
        'semanticsLabel',
        'String?',
        'null',
        'What a screen reader says.',
      ),
    ],
    dos: <String>[
      'Use chips for filters that can be combined.',
      'Keep labels to one or two words.',
    ],
    donts: <String>['Use one for the main action of a screen.'],
  ),
  ComponentInfo(
    slug: 'segmented-control',
    name: 'GlassSegmentedControl',
    category: ComponentCategory.controls,
    summary: 'One of a few views, with a sliding pill.',
    apple: 'Picker with .pickerStyle(.segmented)',
    code: '''
GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'children',
        'Map<T, Widget>',
        'required',
        'Values and their labels.',
      ),
      ComponentProperty('groupValue', 'T', 'required', 'The chosen value.'),
      ComponentProperty(
        'onValueChanged',
        'ValueChanged<T>?',
        'required',
        'Called with the new one. With null it is disabled.',
      ),
      ComponentProperty(
        'padding',
        'EdgeInsetsGeometry',
        'EdgeInsets.all(3.0)',
        'Room around the pill.',
      ),
      ComponentProperty(
        'borderRadius',
        'double?',
        'null',
        'Corner radius; a capsule without it.',
      ),
    ],
    dos: <String>[
      'Use two to four segments with short labels.',
      'Change the content right below it.',
    ],
    donts: <String>[
      'Use it for actions.',
      'Squeeze five or more segments onto a phone.',
    ],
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
      ComponentProperty(
        'neutralValue',
        'double?',
        'null',
        'Where the fill starts.',
      ),
      ComponentProperty(
        'showTicks',
        'bool',
        'false',
        'A mark at every division.',
      ),
      ComponentProperty(
        'minimumLabel',
        'Widget?',
        'null',
        'Text or icon before the track.',
      ),
      ComponentProperty(
        'maximumLabel',
        'Widget?',
        'null',
        'Text or icon after it.',
      ),
      ComponentProperty(
        'showThumb',
        'bool',
        'true',
        'Without it the track is dragged itself.',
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
    properties: <ComponentProperty>[
      ComponentProperty('value', 'bool', 'required', 'Whether it is on.'),
      ComponentProperty(
        'onChanged',
        'ValueChanged<bool>?',
        'required',
        'Called when flipped. With null it is disabled.',
      ),
      ComponentProperty(
        'activeColor',
        'Color?',
        'null',
        'The colour of the track when on.',
      ),
      ComponentProperty(
        'semanticsLabel',
        'String?',
        'null',
        'What it switches, for screen readers.',
      ),
    ],
    dos: <String>[
      'Use it for a setting that applies at once.',
      'Name it with a label beside it.',
    ],
    donts: <String>['Use it for a choice that needs a Save button.'],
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
    properties: <ComponentProperty>[
      ComponentProperty('value', 'double', 'required', 'The number now.'),
      ComponentProperty(
        'onChanged',
        'ValueChanged<double>?',
        'required',
        'Called with the new number. With null it is disabled.',
      ),
      ComponentProperty(
        'semanticsLabel',
        'String',
        'required',
        'What is counted.',
      ),
      ComponentProperty('min', 'double', '0.0', 'The smallest number.'),
      ComponentProperty('max', 'double', '100.0', 'The largest number.'),
      ComponentProperty('step', 'double', '1.0', 'How much one tap changes.'),
    ],
    dos: <String>[
      'Show the number beside it.',
      'Use it for small changes of a small number.',
    ],
    donts: <String>[
      'Use it to reach a number far away; take a slider or a field.',
    ],
  ),
  ComponentInfo(
    slug: 'page-control',
    name: 'GlassPageControl',
    category: ComponentCategory.controls,
    summary: 'Which of a few pages is shown.',
    apple: 'UIPageControl',
    code: '''
GlassPageControl(
  count: 5,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
)''',
    properties: <ComponentProperty>[
      ComponentProperty('count', 'int', 'required', 'How many pages.'),
      ComponentProperty('currentIndex', 'int', 'required', 'The page shown.'),
      ComponentProperty(
        'onChanged',
        'ValueChanged<int>?',
        'null',
        'Makes a tap on either half move.',
      ),
      ComponentProperty(
        'semanticsLabel',
        'String',
        '\'Page\'',
        'What the pages are, for screen readers.',
      ),
    ],
    dos: <String>[
      'Put it under the pages it stands for.',
      'Let the pages be swiped too.',
    ],
    donts: <String>['Use it for more than about ten pages.', 'Use it as tabs.'],
  ),
  ComponentInfo(
    slug: 'progress',
    name: 'GlassProgress',
    category: ComponentCategory.controls,
    summary: 'A bar or a ring for work that runs.',
    apple: 'ProgressView',
    code: '''
const Column(
  children: [
    GlassProgress.linear(value: 0.65),
    GlassProgress.circular(), // unknown wait
  ],
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'value',
        'double?',
        'null',
        'Share done from 0 to 1; without it, an unknown wait.',
      ),
      ComponentProperty(
        'color',
        'Color?',
        'null',
        'The colour of the filled part.',
      ),
      ComponentProperty(
        'thickness',
        'double',
        '6.0',
        'Thickness of the bar; 3.0 for the ring.',
      ),
      ComponentProperty('size', 'double', '24.0', 'Diameter of the ring.'),
      ComponentProperty(
        'semanticsLabel',
        'String',
        '\'Progress\'',
        'What is running.',
      ),
    ],
    dos: <String>['Show a value whenever you know it.', 'Say what is running.'],
    donts: <String>['Show a ring and a bar for the same task.'],
  ),
  ComponentInfo(
    slug: 'gauge',
    name: 'GlassGauge',
    category: ComponentCategory.controls,
    summary: 'A value in a range, as a ring or bar.',
    apple: 'Gauge',
    code: '''
const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'value',
        'double',
        'required',
        'The value, kept within the range.',
      ),
      ComponentProperty('label', 'String', 'required', 'What is measured.'),
      ComponentProperty('min', 'double', '0.0', 'Start of the range.'),
      ComponentProperty('max', 'double', '1.0', 'End of the range.'),
      ComponentProperty(
        'currentValueLabel',
        'String?',
        'null',
        'The value in words; a percentage without it.',
      ),
      ComponentProperty(
        'color',
        'Color?',
        'null',
        'The colour of the filled part.',
      ),
      ComponentProperty(
        'gradient',
        'List<Color>?',
        'null',
        'Colours along the range instead.',
      ),
      ComponentProperty(
        'thickness',
        'double',
        '10.0',
        'Width of the track; 8 for a ring.',
      ),
    ],
    dos: <String>[
      'Use it for a level that has a known range.',
      'Say the unit in currentValueLabel.',
    ],
    donts: <String>[
      'Use it for the progress of a task; that is a progress bar.',
    ],
  ),
  ComponentInfo(
    slug: 'badge',
    name: 'GlassBadge',
    category: ComponentCategory.controls,
    summary: 'A count, word or dot on a corner.',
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
    properties: <ComponentProperty>[
      ComponentProperty('child', 'Widget?', 'null', 'What it sits on.'),
      ComponentProperty(
        'count',
        'int?',
        'null',
        'A number; over 99 shows 99+, 0 hides it.',
      ),
      ComponentProperty(
        'label',
        'String?',
        'null',
        'A word instead of a number.',
      ),
      ComponentProperty('color', 'Color?', 'null', 'Its colour.'),
      ComponentProperty(
        'semanticsLabel',
        'String?',
        'null',
        'What a screen reader says.',
      ),
    ],
    dos: <String>[
      'Use it for news that waits.',
      'Use the dot when the number does not matter.',
    ],
    donts: <String>['Badge many things at once.', 'Write a sentence into it.'],
  ),
  ComponentInfo(
    slug: 'picker',
    name: 'GlassPicker',
    category: ComponentCategory.controls,
    summary: 'One of several, as a menu or a wheel.',
    apple: 'Picker, pickerStyle',
    code: '''
GlassPicker<int>(
  options: const {0: 'Daily', 1: 'Weekly', 2: 'Monthly'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'options',
        'Map<T, String>',
        'required',
        'The values and their names.',
      ),
      ComponentProperty('value', 'T', 'required', 'The chosen value.'),
      ComponentProperty(
        'onChanged',
        'ValueChanged<T>?',
        'required',
        'Called with the new value; null disables it.',
      ),
      ComponentProperty(
        'semanticsLabel',
        'String',
        'required',
        'What is picked.',
      ),
      ComponentProperty('style', 'GlassPickerStyle', 'menu', 'menu or wheel.'),
      ComponentProperty(
        'menuWidth',
        'double',
        '250.0',
        'Largest width of the menu.',
      ),
    ],
    dos: <String>[
      'Use the menu for a choice that is made now and then.',
      'Use the wheel where the neighbours matter, as with a time.',
    ],
    donts: <String>[
      'Hide two choices in a menu; a segmented control shows both.',
    ],
  ),
  ComponentInfo(
    slug: 'date-picker',
    name: 'GlassDatePicker',
    category: ComponentCategory.controls,
    summary: 'A day, a time or both.',
    apple: 'DatePicker',
    code: '''
GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  style: GlassDatePickerStyle.graphical,
)''',
    properties: <ComponentProperty>[
      ComponentProperty('value', 'DateTime', 'required', 'The chosen moment.'),
      ComponentProperty(
        'onChanged',
        'ValueChanged<DateTime>?',
        'required',
        'Called with the new one; null disables it.',
      ),
      ComponentProperty(
        'mode',
        'GlassDatePickerMode',
        'date',
        'date, time or dateAndTime.',
      ),
      ComponentProperty(
        'style',
        'GlassDatePickerStyle',
        'compact',
        'Buttons with a popover, or in place.',
      ),
      ComponentProperty(
        'min',
        'DateTime?',
        'null',
        'The first day that can be chosen.',
      ),
      ComponentProperty('max', 'DateTime?', 'null', 'The last one.'),
      ComponentProperty(
        'minuteInterval',
        'int',
        '1',
        'Steps of the minute wheel.',
      ),
      ComponentProperty(
        'use24HourFormat',
        'bool?',
        'null',
        'As the platform says without it.',
      ),
      ComponentProperty(
        'firstDayOfWeek',
        'int',
        'DateTime.monday',
        'The column a week starts with.',
      ),
    ],
    dos: <String>[
      'Set min and max where not every day makes sense.',
      'Use the compact style in a form.',
    ],
    donts: <String>[
      'Use it for a date of birth without a sensible starting value.',
    ],
  ),
  ComponentInfo(
    slug: 'color-picker',
    name: 'GlassColorPicker',
    category: ComponentCategory.controls,
    summary: 'A colour by swatch, spectrum or sliders.',
    apple: 'ColorPicker',
    code: '''
GlassColorPicker(
  color: colour,
  onChanged: (v) => setState(() => colour = v),
  semanticsLabel: 'Accent colour',
)''',
    properties: <ComponentProperty>[
      ComponentProperty('color', 'Color', 'required', 'The chosen colour.'),
      ComponentProperty(
        'onChanged',
        'ValueChanged<Color>?',
        'required',
        'Called with the new one; null disables it.',
      ),
      ComponentProperty(
        'semanticsLabel',
        'String',
        'required',
        'What the colour is for.',
      ),
      ComponentProperty(
        'style',
        'GlassColorPickerStyle',
        'compact',
        'A well with a popover, or in place.',
      ),
      ComponentProperty(
        'supportsOpacity',
        'bool',
        'true',
        'Whether there is an opacity slider.',
      ),
      ComponentProperty(
        'colorName',
        'String Function(Color color)?',
        'null',
        'How a colour is read out.',
      ),
    ],
    dos: <String>[
      'Offer swatches that suit what they are used for.',
      'Show the result at once.',
    ],
    donts: <String>['Use it where three fixed choices would do.'],
  ),
  ComponentInfo(
    slug: 'menu-button',
    name: 'GlassMenuButton',
    category: ComponentCategory.overlays,
    summary: 'A button that opens a menu beside it.',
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
    properties: <ComponentProperty>[
      ComponentProperty(
        'items',
        'List<GlassMenuItem>',
        'required',
        'The choices.',
      ),
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'Icon or label of the button.',
      ),
      ComponentProperty(
        'semanticsLabel',
        'String',
        'required',
        'What the button opens.',
      ),
      ComponentProperty('menuWidth', 'double', '232.0', 'Width of the menu.'),
      ComponentProperty('enabled', 'bool', 'true', 'Whether it can be opened.'),
    ],
    dos: <String>['Put the destructive choice last.', 'Keep the menu short.'],
    donts: <String>['Hide the main action of a screen in a menu.'],
  ),
  ComponentInfo(
    slug: 'context-menu',
    name: 'GlassContextMenu',
    category: ComponentCategory.overlays,
    summary: 'The panel of a menu, placed by you.',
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
    properties: <ComponentProperty>[
      ComponentProperty(
        'items',
        'List<GlassMenuItem>',
        'required',
        'The choices.',
      ),
      ComponentProperty('width', 'double', '232.0', 'Width of the panel.'),
      ComponentProperty('borderRadius', 'double?', 'null', 'Corner radius.'),
      ComponentProperty(
        'spec',
        'GlassOpticalSpec?',
        'null',
        'The look of the glass.',
      ),
    ],
    dos: <String>[
      'Offer the same actions somewhere visible too.',
      'Open it where the press was.',
    ],
    donts: <String>['Show more than about six rows.'],
  ),
  ComponentInfo(
    slug: 'popover',
    name: 'GlassPopover',
    category: ComponentCategory.overlays,
    summary: 'A small pane beside what it explains.',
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
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'context',
        'BuildContext',
        'required',
        'Of the widget it opens beside.',
      ),
      ComponentProperty(
        'builder',
        'WidgetBuilder',
        'required',
        'What is in it.',
      ),
      ComponentProperty('maxWidth', 'double', '320.0', 'The widest it grows.'),
      ComponentProperty(
        'padding',
        'EdgeInsetsGeometry',
        'EdgeInsets.all(16.0)',
        'Space around the content.',
      ),
      ComponentProperty(
        'barrierDismissible',
        'bool',
        'true',
        'A tap outside closes it.',
      ),
    ],
    dos: <String>['Use it for a little detail that can be dismissed.'],
    donts: <String>['Put a long task into it; use a sheet.'],
  ),
  ComponentInfo(
    slug: 'sheet',
    name: 'showGlassSheet',
    category: ComponentCategory.overlays,
    summary: 'A short task over the screen.',
    apple: '.sheet with presentationDetents',
    code: '''
showGlassSheet<void>(
  context: context,
  builder: (context) => const PlaylistPicker(),
);''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'context',
        'BuildContext',
        'required',
        'Where it is opened from.',
      ),
      ComponentProperty(
        'builder',
        'WidgetBuilder',
        'required',
        'What is in it.',
      ),
      ComponentProperty(
        'desktopMaxWidth',
        'double',
        '520.0',
        'Width on a wide screen.',
      ),
      ComponentProperty(
        'barrierDismissible',
        'bool',
        'true',
        'A tap outside closes it.',
      ),
      ComponentProperty(
        'barrierColor',
        'Color',
        'Color(0x73000000)',
        'The dimming behind it.',
      ),
      ComponentProperty(
        'detents',
        'List<GlassSheetDetent>?',
        'null',
        'Heights it rests at.',
      ),
      ComponentProperty(
        'initialDetent',
        'GlassSheetDetent?',
        'null',
        'The one it opens at.',
      ),
    ],
    dos: <String>[
      'Use it for one task with a clear end.',
      'Give it a way out that can be seen.',
    ],
    donts: <String>['Open a sheet from a sheet.'],
  ),
  ComponentInfo(
    slug: 'alert',
    name: 'showGlassAlert',
    category: ComponentCategory.overlays,
    summary: 'A question that must be answered.',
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
    properties: <ComponentProperty>[
      ComponentProperty(
        'context',
        'BuildContext',
        'required',
        'Where it is opened from.',
      ),
      ComponentProperty('title', 'String', 'required', 'The question.'),
      ComponentProperty('message', 'String?', 'null', 'What happens next.'),
      ComponentProperty(
        'actions',
        'List<GlassAlertAction<T>>',
        'required',
        'The answers.',
      ),
      ComponentProperty(
        'spec',
        'GlassOpticalSpec?',
        'null',
        'The look of the glass.',
      ),
    ],
    dos: <String>[
      'Ask only when it matters.',
      'Name buttons by what they do, such as Delete.',
    ],
    donts: <String>[
      'Use it to tell something; take a toast.',
      'Answer with Yes and No.',
    ],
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
    properties: <ComponentProperty>[
      ComponentProperty(
        'context',
        'BuildContext',
        'required',
        'Where it is opened from.',
      ),
      ComponentProperty(
        'actions',
        'List<GlassAlertAction<T>>',
        'required',
        'The choices.',
      ),
      ComponentProperty('title', 'String?', 'null', 'What they are about.'),
      ComponentProperty('message', 'String?', 'null', 'A line more.'),
      ComponentProperty(
        'cancelLabel',
        'String',
        '\'Cancel\'',
        'The way out, added if no action cancels.',
      ),
    ],
    dos: <String>[
      'Mark the destructive choice.',
      'Start with the most likely one.',
    ],
    donts: <String>['Offer a long list; use a sheet.'],
  ),
  ComponentInfo(
    slug: 'toast',
    name: 'showGlassToast',
    category: ComponentCategory.overlays,
    summary: 'A short note that leaves by itself.',
    apple: 'None: a notice of the app’s own',
    code: '''
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
);''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'context',
        'BuildContext',
        'required',
        'Where it is shown.',
      ),
      ComponentProperty('message', 'String', 'required', 'What happened.'),
      ComponentProperty(
        'icon',
        'Widget?',
        'null',
        'A glyph before the message.',
      ),
      ComponentProperty('actionLabel', 'String?', 'null', 'Such as Undo.'),
      ComponentProperty(
        'onAction',
        'VoidCallback?',
        'null',
        'What the action does.',
      ),
      ComponentProperty(
        'duration',
        'Duration',
        'Duration(seconds: 3)',
        'How long it stays.',
      ),
    ],
    dos: <String>[
      'Say what happened in a few words.',
      'Offer Undo when something was removed.',
    ],
    donts: <String>['Put an error that must be read into a toast.'],
  ),
  ComponentInfo(
    slug: 'search-bar',
    name: 'GlassSearchBar',
    category: ComponentCategory.input,
    summary: 'A capsule to search in.',
    apple: '.searchable',
    code: '''
GlassSearchBar(
  placeholder: 'Search songs',
  onChanged: (query) => setState(() => this.query = query),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'placeholder',
        'String',
        '\'Search\'',
        'What can be searched.',
      ),
      ComponentProperty(
        'controller',
        'TextEditingController?',
        'null',
        'To read or set the text.',
      ),
      ComponentProperty(
        'onChanged',
        'ValueChanged<String>?',
        'null',
        'Called as one types.',
      ),
      ComponentProperty(
        'onSubmitted',
        'ValueChanged<String>?',
        'null',
        'Called on Enter.',
      ),
      ComponentProperty(
        'autofocus',
        'bool',
        'false',
        'Takes the focus at once.',
      ),
    ],
    dos: <String>[
      'Say in the placeholder what is searched.',
      'Show results as one types when it is quick.',
    ],
    donts: <String>['Use it as a plain text field.'],
  ),
  ComponentInfo(
    slug: 'text-field',
    name: 'GlassTextField',
    category: ComponentCategory.input,
    summary: 'A line of text with hint and error.',
    apple: 'TextField',
    code: '''
GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  errorText: valid ? null : 'Enter an email address.',
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'placeholder',
        'String?',
        'null',
        'A hint while empty.',
      ),
      ComponentProperty(
        'errorText',
        'String?',
        'null',
        'What is wrong, shown below.',
      ),
      ComponentProperty(
        'prefix',
        'Widget?',
        'null',
        'A glyph before the text.',
      ),
      ComponentProperty(
        'keyboardType',
        'TextInputType?',
        'null',
        'Which keyboard comes up.',
      ),
      ComponentProperty(
        'obscureText',
        'bool',
        'false',
        'Hides the text, for passwords.',
      ),
      ComponentProperty('enabled', 'bool', 'true', 'Whether it can be edited.'),
      ComponentProperty('maxLines', 'int', '1', 'How many lines show.'),
      ComponentProperty(
        'onChanged',
        'ValueChanged<String>?',
        'null',
        'Called as one types.',
      ),
    ],
    dos: <String>['Say how to fix an error.', 'Choose the keyboard that fits.'],
    donts: <String>['Rely on the placeholder alone for a long form.'],
  ),
  ComponentInfo(
    slug: 'secure-field',
    name: 'GlassSecureField',
    category: ComponentCategory.input,
    summary: 'A password with a button to see it.',
    apple: 'SecureField',
    code: '''
const GlassSecureField(
  placeholder: 'Password',
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'controller',
        'TextEditingController?',
        'null',
        'The text, if you need it.',
      ),
      ComponentProperty('placeholder', 'String?', 'null', 'Hint while empty.'),
      ComponentProperty(
        'errorText',
        'String?',
        'null',
        'Shown below when the input is wrong.',
      ),
      ComponentProperty(
        'onChanged',
        'ValueChanged<String>?',
        'null',
        'Called on every edit.',
      ),
      ComponentProperty(
        'revealable',
        'bool',
        'true',
        'Whether the characters can be shown.',
      ),
      ComponentProperty('enabled', 'bool', 'true', 'Whether it can be edited.'),
    ],
    dos: <String>[
      'Keep the button that shows the characters.',
      'Say what is wrong in errorText.',
    ],
    donts: <String>['Use it for text that is not secret.'],
  ),
  ComponentInfo(
    slug: 'text-editor',
    name: 'GlassTextEditor',
    category: ComponentCategory.input,
    summary: 'Several lines that grow as you write.',
    apple: 'TextEditor',
    code: '''
const GlassTextEditor(
  placeholder: 'Write a note',
  minLines: 3,
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'controller',
        'TextEditingController?',
        'null',
        'The text, if you need it.',
      ),
      ComponentProperty('placeholder', 'String?', 'null', 'Hint while empty.'),
      ComponentProperty(
        'errorText',
        'String?',
        'null',
        'Shown below when the input is wrong.',
      ),
      ComponentProperty(
        'onChanged',
        'ValueChanged<String>?',
        'null',
        'Called on every edit.',
      ),
      ComponentProperty('minLines', 'int', '4', 'The height it starts with.'),
      ComponentProperty(
        'maxLines',
        'int',
        '10',
        'Grows up to this, then scrolls.',
      ),
      ComponentProperty('enabled', 'bool', 'true', 'Whether it can be edited.'),
    ],
    dos: <String>[
      'Use it for text that may run to several lines.',
      'Give it a clear placeholder.',
    ],
    donts: <String>['Use it for a name or an address; a text field is better.'],
  ),
  ComponentInfo(
    slug: 'card',
    name: 'GlassCard',
    category: ComponentCategory.input,
    summary: 'A floating, pressable pane of content.',
    apple: 'GroupBox on a glassEffect',
    code: '''
GlassCard(
  onPressed: openAlbum,
  child: const Text('Sunset'),
)''',
    properties: <ComponentProperty>[
      ComponentProperty('child', 'Widget', 'required', 'The content.'),
      ComponentProperty(
        'padding',
        'EdgeInsetsGeometry',
        'EdgeInsets.all(16.0)',
        'Space around the content.',
      ),
      ComponentProperty('borderRadius', 'double?', 'null', 'Corner radius.'),
      ComponentProperty(
        'onPressed',
        'VoidCallback?',
        'null',
        'Makes the whole card a button.',
      ),
      ComponentProperty(
        'semanticsLabel',
        'String?',
        'null',
        'What a screen reader says.',
      ),
    ],
    dos: <String>[
      'Keep one subject on a card.',
      'Make the whole card one target.',
    ],
    donts: <String>[
      'Put a glass button on a card.',
      'Fill a long list with cards.',
    ],
  ),
  ComponentInfo(
    slug: 'list',
    name: 'GlassListSection',
    category: ComponentCategory.input,
    summary: 'Rows on one pane of glass.',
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
    properties: <ComponentProperty>[
      ComponentProperty(
        'children',
        'List<Widget>',
        'required',
        'The rows, usually GlassListTile.',
      ),
      ComponentProperty('header', 'String?', 'null', 'A caption above.'),
      ComponentProperty('footer', 'String?', 'null', 'A note below.'),
      ComponentProperty(
        'spec',
        'GlassOpticalSpec?',
        'null',
        'The look of the glass.',
      ),
    ],
    dos: <String>[
      'Group rows that belong together.',
      'Use a chevron only for rows that lead on.',
    ],
    donts: <String>[
      'Put hundreds of rows into one section: it does not build lazily.',
    ],
  ),
  ComponentInfo(
    slug: 'disclosure-group',
    name: 'GlassDisclosureGroup',
    category: ComponentCategory.input,
    summary: 'A row that unfolds its contents.',
    apple: 'DisclosureGroup',
    code: '''
const GlassDisclosureGroup(
  title: 'Advanced',
  children: [Text('Proxy'), Text('DNS')],
)''',
    properties: <ComponentProperty>[
      ComponentProperty('title', 'String', 'required', 'The name of the row.'),
      ComponentProperty(
        'children',
        'List<Widget>',
        'required',
        'What unfolds.',
      ),
      ComponentProperty(
        'leading',
        'Widget?',
        'null',
        'An icon before the title.',
      ),
      ComponentProperty(
        'initiallyExpanded',
        'bool',
        'false',
        'Open at the start.',
      ),
      ComponentProperty(
        'expanded',
        'bool?',
        'null',
        'Set it to control it yourself.',
      ),
      ComponentProperty(
        'onExpansionChanged',
        'ValueChanged<bool>?',
        'null',
        'Called when it is tapped.',
      ),
    ],
    dos: <String>[
      'Hide details that few people need.',
      'Name the row after what is inside.',
    ],
    donts: <String>[
      'Nest groups more than one deep.',
      'Hide the main content of a screen.',
    ],
  ),
  ComponentInfo(
    slug: 'swipe-actions',
    name: 'GlassSwipeActions',
    category: ComponentCategory.input,
    summary: 'Actions that a swipe brings out.',
    apple: 'swipeActions(edge:allowsFullSwipe:content:)',
    code: '''
GlassSwipeActions(
  trailing: [
    GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
  ],
  child: const GlassListTile(title: 'Harbour at dusk'),
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'child',
        'Widget',
        'required',
        'The row, usually a GlassListTile.',
      ),
      ComponentProperty(
        'leading',
        'List<GlassSwipeAction>',
        '<GlassSwipeAction>[]',
        'Actions at the start.',
      ),
      ComponentProperty(
        'trailing',
        'List<GlassSwipeAction>',
        '<GlassSwipeAction>[]',
        'Actions at the end.',
      ),
      ComponentProperty(
        'allowsFullSwipe',
        'bool',
        'true',
        'A long swipe runs the first action.',
      ),
      ComponentProperty(
        'actionWidth',
        'double',
        '80.0',
        'Width of one action.',
      ),
    ],
    dos: <String>[
      'Offer the same actions somewhere visible too.',
      'Put the most likely action first; it lies at the edge.',
    ],
    donts: <String>['Put more than three actions on a side.'],
  ),
  ComponentInfo(
    slug: 'content-unavailable',
    name: 'GlassContentUnavailable',
    category: ComponentCategory.input,
    summary: 'What to show where nothing is.',
    apple: 'ContentUnavailableView',
    code: '''
GlassContentUnavailable(
  title: 'No results',
  icon: const Icon(Icons.search),
  description: 'Check the spelling or try another word.',
  actions: [GlassButton(onPressed: undo, child: const Text('Clear search'))],
)''',
    properties: <ComponentProperty>[
      ComponentProperty(
        'title',
        'String',
        'required',
        'What is missing, in a few words.',
      ),
      ComponentProperty('icon', 'Widget?', 'null', 'A large quiet icon.'),
      ComponentProperty(
        'description',
        'String?',
        'null',
        'Why, and what to do.',
      ),
      ComponentProperty(
        'actions',
        'List<Widget>',
        '<Widget>[]',
        'What can be done.',
      ),
      ComponentProperty(
        'padding',
        'EdgeInsetsGeometry',
        'EdgeInsets.all(24.0)',
        'Space around it.',
      ),
    ],
    dos: <String>['Say what to do next.', 'Keep the title short and plain.'],
    donts: <String>['Use it while something is still loading.'],
  ),
];
