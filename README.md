<h1 align="center">liquid_glass_design</h1>

<p align="center">
  <b>Liquid Glass for Flutter.</b><br>
  Glass that bends what lies behind it, catches light on its rim and throws a shadow.
</p>

<p align="center">
  <a href="https://pub.dev/packages/liquid_glass_design"><img src="https://img.shields.io/pub/v/liquid_glass_design?label=pub&color=0EA5E9" alt="pub version"></a>
  <a href="https://pub.dev/packages/liquid_glass_design/score"><img src="https://img.shields.io/pub/points/liquid_glass_design" alt="pub points"></a>
  <a href="https://pub.dev/packages/liquid_glass_design/score"><img src="https://img.shields.io/pub/likes/liquid_glass_design" alt="pub likes"></a>
  <a href="https://github.com/alisinaee/liquid_glass_design/actions/workflows/ci.yml"><img src="https://github.com/alisinaee/liquid_glass_design/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/platforms-android%20%7C%20ios%20%7C%20web%20%7C%20macos%20%7C%20windows%20%7C%20linux-blue" alt="platforms">
  <a href="https://github.com/alisinaee/liquid_glass_design/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-green" alt="MIT license"></a>
  <a href="https://alisinaee.github.io/packages/"><img src="https://img.shields.io/badge/more%20packages-Ali%20Sinaee-0EA5E9?logo=dart&logoColor=white" alt="More Flutter & Dart packages by Ali Sinaee"></a>
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/hero.webp" alt="Glass buttons, a list, a search bar, a tab bar, an alert, a menu and a toast over coloured waves" width="800">
</p>

<p align="center">
  <b><a href="https://alisinaee.github.io/liquid_glass_design/">Live gallery</a></b>
  &nbsp;&middot;&nbsp;
  <b><a href="#catalog">Catalog</a></b>
  &nbsp;&middot;&nbsp;
  <b><a href="#quick-start">Quick start</a></b>
</p>

## Why

- **Real refraction.** Glass bends what lies behind it, with Impeller and on the web (there inside a `GlassScene`).
- **Shared backdrop.** The glass of a `GlassLayerGroup` shares copies of the screen and one blur, instead of one for each piece.
- **A whole kit.** Bars, controls, menus, sheets, alerts, fields and lists, with tokens in the style of Apple.
- **No dependency** besides Flutter.

It is inspired by Apple's Liquid Glass. It does not claim to match it, and it is not affiliated with Apple.

## Contents

[Catalog](#catalog) · [Quick start](#quick-start) · [From SwiftUI](#from-swiftui-to-flutter) · [Components](#components) · [Material](#material) · [When to use glass](#when-to-use-glass) · [Accessibility](#accessibility) · [Platforms and speed](#platforms-and-speed) · [Live examples](#live-examples) · [Limits](#limits) · [Troubleshooting](#troubleshooting)

## Catalog

### Catalog: Material

| | | |
| --- | --- | --- |
| ![GlassSurface in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/surface.webp)<br>[**GlassSurface**](#glasssurface)<br>The material itself | ![Variants in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/variants.webp)<br>[**Variants**](#variants)<br>Four looks | ![Tint in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/tint.webp)<br>[**Tint**](#tint)<br>Colour, darker or lighter |
| ![Corners in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/corners.webp)<br>[**Corners**](#corners)<br>Continuous curves | ![Springs in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/springs.webp)<br>[**Springs**](#springs)<br>Jelly and motion | ![GlassLayerGroup in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/layer-group.webp)<br>[**GlassLayerGroup**](#glasslayergroup)<br>Shared light and backdrop |
| ![GlassMerge in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/merge.webp)<br>[**GlassMerge**](#glassmerge)<br>Glass flows together | ![Morphing in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/morph.webp)<br>[**Morphing**](#morphing)<br>Grows and melts | ![GlassLight in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/light.webp)<br>[**GlassLight**](#glasslight)<br>Light that can move |
| ![GlassScene in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/scene.webp)<br>[**GlassScene**](#glassscene)<br>Refraction on the web |  |  |

### Catalog: Bars

| | | |
| --- | --- | --- |
| ![GlassNavigationBar in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/navigation-bar.webp)<br>[**GlassNavigationBar**](#glassnavigationbar)<br>Title and actions | ![SliverGlassNavigationBar in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/sliver-navigation-bar.webp)<br>[**SliverGlassNavigationBar**](#sliverglassnavigationbar)<br>Large title that shrinks | ![GlassTabBar in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/tab-bar.webp)<br>[**GlassTabBar**](#glasstabbar)<br>Tabs, search, accessory |
| ![GlassToolbar in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/toolbar.webp)<br>[**GlassToolbar**](#glasstoolbar)<br>Groups of actions | ![GlassButtonGroup in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/button-group.webp)<br>[**GlassButtonGroup**](#glassbuttongroup)<br>One capsule, several actions | ![GlassSidebar in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/sidebar.webp)<br>[**GlassSidebar**](#glasssidebar)<br>Navigation at the side |
| ![GlassSplitView in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/split-view.webp)<br>[**GlassSplitView**](#glasssplitview)<br>Sidebar and detail | ![GlassScrollEdge in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/scroll-edge.webp)<br>[**GlassScrollEdge**](#glassscrolledge)<br>Content fades under bars |  |

### Catalog: Buttons and controls

| | | |
| --- | --- | --- |
| ![GlassButton in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/button.webp)<br>[**GlassButton**](#glassbutton)<br>Four weights | ![GlassChip in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/chip.webp)<br>[**GlassChip**](#glasschip)<br>Filter, choose, remove | ![GlassSegmentedControl in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/segmented-control.webp)<br>[**GlassSegmentedControl**](#glasssegmentedcontrol)<br>One of a few |
| ![GlassSlider in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/slider.webp)<br>[**GlassSlider**](#glassslider)<br>A value on a track | ![GlassSwitch in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/switch.webp)<br>[**GlassSwitch**](#glassswitch)<br>On or off | ![GlassStepper in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/stepper.webp)<br>[**GlassStepper**](#glassstepper)<br>One step down or up |
| ![GlassPageControl in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/page-control.webp)<br>[**GlassPageControl**](#glasspagecontrol)<br>Page dots | ![GlassProgress in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/progress.webp)<br>[**GlassProgress**](#glassprogress)<br>Bar or ring | ![GlassBadge in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/badge.webp)<br>[**GlassBadge**](#glassbadge)<br>Count, word or dot |

### Catalog: Menus and overlays

| | | |
| --- | --- | --- |
| ![GlassMenuButton in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/menu-button.webp)<br>[**GlassMenuButton**](#glassmenubutton)<br>Menu beside a button | ![GlassContextMenu in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/context-menu.webp)<br>[**GlassContextMenu**](#glasscontextmenu)<br>The menu panel | ![GlassPopover in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/popover.webp)<br>[**GlassPopover**](#glasspopover)<br>A small pane of detail |
| ![showGlassSheet in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/sheet.webp)<br>[**showGlassSheet**](#showglasssheet)<br>A short task | ![showGlassAlert in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/alert.webp)<br>[**showGlassAlert**](#showglassalert)<br>A question to answer | ![showGlassActionSheet in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/action-sheet.webp)<br>[**showGlassActionSheet**](#showglassactionsheet)<br>Choices about one thing |
| ![showGlassToast in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/toast.webp)<br>[**showGlassToast**](#showglasstoast)<br>A note that leaves |  |  |

### Catalog: Input and content

| | | |
| --- | --- | --- |
| ![GlassSearchBar in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/search-bar.webp)<br>[**GlassSearchBar**](#glasssearchbar)<br>Search with a clear button | ![GlassTextField in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/text-field.webp)<br>[**GlassTextField**](#glasstextfield)<br>Hint and error | ![GlassCard in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/card.webp)<br>[**GlassCard**](#glasscard)<br>Floating content |
| ![GlassListSection in the gallery](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/list.webp)<br>[**GlassListSection**](#glasslistsection)<br>Rows on one pane |  |  |

## Quick start

It needs Flutter 3.41 or newer.

```bash
flutter pub add liquid_glass_design
```

```dart
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlassShaderRegistry.load(); // Real glass in the first frame.
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    // Here, so that sheets, menus and alerts get the theme and the scene too.
    builder: (context, child) => AppleTheme(
      data: AppleThemeData.dark(),
      child: GlassScene(
        background: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0EA5E9), Color(0xFF7C3AED)],
            ),
          ),
        ),
        child: child!,
      ),
    ),
    home: Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: GlassButton(onPressed: () {}, child: const Text('Hello')),
      ),
    ),
  );
}
```

Put something colourful behind the glass. On a plain background it has little to bend. Without an `AppleTheme` the components use the dark one.

## From SwiftUI to Flutter

| SwiftUI | Here | Note |
| --- | --- | --- |
| `glassEffect` | `GlassSurface` | Shape by `borderRadius` |
| `Glass.regular` | `AppleTheme.of(context).glass` or `GlassOpticalSpec.iosRegular` | The theme's glass is the default |
| `Glass.clear` | `GlassOpticalSpec.iosClear` | App decides about dimming behind it |
| `Glass.identity` | `presence: 0` | Draws no glass |
| `tint` | `GlassSurface.tint`, `GlassMerge.tint` | Any colour; its alpha is the strength. Darker or lighter: `spec.copyWith(tint:)` |
| `interactive` | `draggable`, `hoverScale`, `hoverGlow`, `onPressed` | App decides which |
| `GlassEffectContainer` | `GlassMerge` | `spacing` as in SwiftUI. `GlassLayerGroup` only shares light and backdrop |
| `glassEffectID` | `GlassSurface.glassId` | No namespace: ids are per `GlassMerge` |
| `glassEffectUnion` | `GlassSurface.glassUnion` | One shape around all with the same value |
| `glassEffectTransition` | `GlassSurface.glassTransition` | `GlassTransition.matchedGeometry`, `.materialize`, `.identity`. Outside a `GlassMerge`, use `presence` |
| `.glass` | `GlassButton` | |
| `.glassProminent` | `GlassButtonVariant.prominent` | |
| `ToolbarSpacer` | `GlassToolbarSpacer` | `.flexible()` or `.fixed()` |
| `tabBarMinimizeBehavior` | `GlassTabBar.minimized` | App decides, for example on scroll |
| `tabViewBottomAccessory` | `GlassTabBar.accessory` | |
| `Tab(role: .search)` | `searchIcon`, `onSearchTap` | App decides what opens |
| `scrollEdgeEffectStyle` | `GlassScrollEdge` | A fade only. App decides its height |
| `backgroundExtensionEffect` | not yet | |
| `ConcentricRectangle` | not yet | App decides the inner radius of a `SuperellipseBorder` |
| `searchable` | `GlassSearchBar` | App decides its place and the search |
| `Menu` | `GlassMenuButton` | |
| `alert` | `showGlassAlert` | |
| `confirmationDialog` | `showGlassActionSheet` | |
| `sheet` | `showGlassSheet` | No detents or drag to close |
| `popover` | `showGlassPopover` | Beside the widget of its `context`. `GlassPopover` is the panel |
| `Stepper` | `GlassStepper` | |
| `ProgressView` | `GlassProgress` | |
| Page control | `GlassPageControl` | |

## Components

The snippets use your own values and callbacks, such as `index` or `save`.

### Bars

#### GlassNavigationBar

A title between a way back and the actions of the screen.

<details>
<summary>Code and options</summary>

```dart
GlassNavigationBar(
  title: const Text('Library'),
  leading: IconButton(onPressed: back, icon: const Icon(Icons.arrow_back)),
  trailing: IconButton(onPressed: more, icon: const Icon(Icons.more_horiz)),
)
```

Options: `height`, `borderRadius`, `padding`, `spec`.

</details>

#### SliverGlassNavigationBar

A large title that becomes a small one as the content scrolls under the bar.

<details>
<summary>Code and options</summary>

```dart
CustomScrollView(
  slivers: [
    const SliverGlassNavigationBar(title: Text('Inbox')),
    SliverList.builder(
      itemCount: 40,
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
```

Options: `leading`, `trailing`, `expandedHeight`, `collapsedHeight`.

</details>

#### GlassTabBar

A floating capsule of tabs, with an optional search button and an accessory such as a mini player.

<details>
<summary>Code and options</summary>

```dart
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
)
```

Options: `minimized` (your app sets it), `accessory` (48 px high, without glass of its own), `maxWidth`, `GlassTabItem.activeIcon`.

</details>

#### GlassToolbar

Actions in groups of glass, set apart by spacers. It scrolls sideways if the groups do not fit.

<details>
<summary>Code and options</summary>

```dart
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
)
```

Options: `GlassToolbarSpacer.fixed(10)`, `GlassToolbarItem.menuItems` for a pull-down menu, `onPressed: null` to disable.

</details>

#### GlassButtonGroup

Related actions on one capsule, lying or standing.

<details>
<summary>Code and options</summary>

```dart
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
)
```

Options: `axis`, `spec`, `enableHaptics`.

</details>

#### GlassSidebar

A pane of navigation at the side that can be put away.

<details>
<summary>Code and options</summary>

```dart
GlassSidebar(
  collapsed: hidden,
  child: Column(children: rows),
)
```

Options: `width`, `padding`, `borderRadius`.

</details>

#### GlassSplitView

A glass sidebar beside the content it chooses.

<details>
<summary>Code and options</summary>

```dart
GlassSplitView(
  sidebar: Column(children: rows),
  detail: const Text('The chosen note'),
  sidebarCollapsed: hidden,
)
```

Options: `sidebarWidth`, `gap`, `padding`. Your app decides when to collapse it.

</details>

#### GlassScrollEdge

Content fades out where it runs under a floating bar. Wrap the scrolling content, not the bar.

<details>
<summary>Code and options</summary>

```dart
GlassScrollEdge(
  top: 80,
  bottom: 96,
  child: ListView(children: rows),
)
```

Options: `color`, the colour of the page. Give it if there is glass inside the content, so that the glass still sees what is behind.

</details>

### Buttons and controls

#### GlassButton

Four weights of button. Use one prominent button for the main action of a screen.

<details>
<summary>Code and options</summary>

```dart
GlassButton(
  variant: GlassButtonVariant.prominent,
  onPressed: save,
  child: const Text('Save'),
)
```

Options: `variant` (`prominent`, `regular`, `tinted`, `icon`), `accentColor`, `semanticsLabel`, `onPressed: null` to disable.

</details>

#### GlassChip

A small capsule to filter, choose or remove.

<details>
<summary>Code and options</summary>

```dart
GlassChip(
  label: 'Music',
  selected: music,
  onPressed: () => setState(() => music = !music),
)
```

Options: `icon`, `onDeleted` for a remove button.

</details>

#### GlassSegmentedControl

One of a few views, with a pill that slides to it.

<details>
<summary>Code and options</summary>

```dart
GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
)
```

Options: `borderRadius`, `padding`, `onValueChanged: null` to disable.

</details>

#### GlassSlider

A value along a track. The knob turns to glass while touched.

<details>
<summary>Code and options</summary>

```dart
GlassSlider(
  value: volume,
  onChanged: (v) => setState(() => volume = v),
  semanticsLabel: 'Volume',
)
```

Options: `min`, `max`, `divisions`, `activeColor`, `focusNode`, `onChanged: null` to disable. Arrow keys, Home, End and screen readers move it too.

</details>

#### GlassSwitch

On or off. The knob turns to glass while touched.

<details>
<summary>Code and options</summary>

```dart
GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  semanticsLabel: 'Wi-Fi',
)
```

Options: `activeColor`, `enableHaptics`.

</details>

#### GlassStepper

One step down or up.

<details>
<summary>Code and options</summary>

```dart
GlassStepper(
  value: guests,
  max: 8,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
```

Options: `min`, `step`, `formatValue`. It shows no number itself.

</details>

#### GlassPageControl

Which of a few pages is shown. Tap either half, or use the arrow keys, to move.

<details>
<summary>Code and options</summary>

```dart
GlassPageControl(
  count: 5,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
)
```

Options: `formatValue`, `semanticsLabel`.

</details>

#### GlassProgress

A bar or a ring, for a known share or an unknown wait.

<details>
<summary>Code and options</summary>

```dart
const Column(
  children: [
    GlassProgress.linear(value: 0.65),
    GlassProgress.circular(), // Unknown wait.
  ],
)
```

Options: `color`, `thickness`, `size` for the ring.

</details>

#### GlassBadge

A count, a word or a dot on the corner of something.

<details>
<summary>Code and options</summary>

```dart
GlassBadge(
  count: 3,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
```

Options: `label` for a word, neither for a dot, `color`.

</details>

### Menus and overlays

#### GlassMenuButton

A button that opens its menu right beside itself.

<details>
<summary>Code and options</summary>

```dart
GlassMenuButton(
  semanticsLabel: 'More actions',
  items: [
    GlassMenuItem(label: 'Copy', onSelected: copy),
    GlassMenuItem(label: 'Delete', destructive: true, onSelected: delete),
  ],
  child: const Icon(Icons.more_horiz),
)
```

Options: `menuWidth`, `enabled`, `GlassMenuItem.icon`.

</details>

#### GlassContextMenu

The panel of a menu, to place where you need it. It does not open by long press by itself.

<details>
<summary>Code and options</summary>

```dart
GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
  ],
)
```

Options: `width`, `borderRadius`.

</details>

#### GlassPopover

A small pane of detail. `showGlassPopover` opens it beside a widget.

<details>
<summary>Code and options</summary>

```dart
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
```

Options: `maxWidth`, `padding`, `barrierDismissible`, `tierPolicy`, `spec`. `GlassPopover` is the panel by itself, for your app to place.

</details>

#### showGlassSheet

A sheet from the bottom on a narrow screen, in the middle on a wide one (720 px and up).

<details>
<summary>Code and options</summary>

```dart
showGlassSheet<void>(
  context: context,
  builder: (context) => const Text('Add to a playlist'),
)
```

Options: `desktopMaxWidth`, `barrierDismissible`. `GlassSheet` is the panel by itself. The content is already on glass, so put no glass into it.

</details>

#### showGlassAlert

A question that must be answered before going on.

<details>
<summary>Code and options</summary>

```dart
showGlassAlert<bool>(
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
)
```

Options: `message`, `GlassAlertAction.onPressed`. It returns the `value` of the chosen action. `GlassAlert` is the panel by itself.

</details>

#### showGlassActionSheet

Choices about one thing, with a way out. A cancel action is added if you give none.

<details>
<summary>Code and options</summary>

```dart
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
)
```

Options: `message`, `cancelLabel`.

</details>

#### showGlassToast

A short note at the top that goes away by itself.

<details>
<summary>Code and options</summary>

```dart
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
)
```

Options: `duration`. It returns a `GlassToastHandle` with `dismiss()`. A new toast replaces the one before. `GlassToast` is the panel by itself.

</details>

### Input and content

#### GlassSearchBar

A capsule to search in, with a button to clear it.

<details>
<summary>Code and options</summary>

```dart
GlassSearchBar(
  placeholder: 'Search songs',
  onChanged: (text) => setState(() => query = text),
)
```

Options: `controller`, `onSubmitted`, `autofocus`. Your app does the searching.

</details>

#### GlassTextField

A line of text, with an icon, a hint and an error.

<details>
<summary>Code and options</summary>

```dart
GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  errorText: valid ? null : 'Enter an email address.',
)
```

Options: `prefix`, `suffix`, `obscureText`, `maxLines`, `enabled`.

</details>

#### GlassCard

A pane for content that floats above the rest, and can be pressed.

<details>
<summary>Code and options</summary>

```dart
GlassCard(
  onPressed: open,
  child: const Text('Sunset'),
)
```

Options: `padding`, `borderRadius`, `semanticsLabel`.

</details>

#### GlassListSection

Rows on one pane of glass, with a header and a footer.

<details>
<summary>Code and options</summary>

```dart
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
)
```

Options: `footer`, `GlassListTile.subtitle`, `selected`.

</details>

## Material

#### GlassSurface

The material itself: it bends, blurs and tints what lies behind it, catches light on its rim and throws a shadow.

<details>
<summary>Code and options</summary>

```dart
GlassSurface(
  borderRadius: 40,
  padding: const EdgeInsets.all(24),
  child: const Text('Glass'),
)
```

| Option | What it does |
| --- | --- |
| `spec` | The look |
| `borderRadius`, `cornerExponent` | Continuous corners |
| `presence` | How far it has appeared, 0 to 1. It does not fade `child` |
| `draggable`, `stretch` | Pull it like jelly |
| `hoverShift`, `hoverScale`, `hoverGlow`, `hoverLens` | React to the pointer |
| `float`, `floatPhase` | Float up and down |
| `thickness` | Give neighbours the same value so they bend alike |
| `onPressed`, `semanticsLabel` | Use it as a control |

</details>

#### Variants

Regular for most controls, clear only over rich pictures, frosted where text must stay calm, droplet as a lens.

<details>
<summary>Code and options</summary>

```dart
GlassSurface(
  spec: GlassOpticalSpec.iosClear.copyWith(blurSigma: 6, edgeBend: 100),
  child: const Text('Your own look'),
)
```

The presets are `iosRegular`, `iosClear`, `frosted`, `droplet` and `resWebDefault`. Every value of a `GlassOpticalSpec` can be changed with `copyWith`.

</details>

#### Tint

A colour in the glass: what lies behind still shows through it. Its alpha says how strong it is. A look can also be darker or lighter.

<details>
<summary>Code and options</summary>

```dart
GlassSurface(
  tint: const Color(0xFF007AFF).withValues(alpha: 0.75),
  child: const Text('Blue'),
)
```

With an alpha of 0.4 or more, text and icons in `child` that name no colour turn white or black, whichever reads better. It works in every renderer; as a solid surface (high contrast, low power) the colour is darkened or lightened until that text reads at 4.5:1. Check text over your own pictures: with a weak tint the picture decides.

Only darker or lighter, from -1 to 1: `spec: AppleTheme.of(context).glass.copyWith(tint: 0.35)`.

</details>

#### Corners

`SuperellipseBorder` draws continuous corners: the curve starts early and never kinks.

<details>
<summary>Code and options</summary>

```dart
Container(
  decoration: const ShapeDecoration(
    color: Color(0x14FFFFFF),
    shape: SuperellipseBorder(radius: 36),
  ),
)
```

</details>

#### Springs

`GlassSpring` is a damped spring, the same at every frame rate. Glass can also be pulled like jelly.

<details>
<summary>Code and options</summary>

```dart
GlassSurface(draggable: true, stretch: 1.6, child: const Text('Pull me'))
```

A spring for your own motion, with an `AnimationController`:

```dart
controller.animateWith(
  GlassSpring(start: controller.value, end: 1, dampingRatio: 0.8),
);
```

Options: `velocity`, `frequency`, `dampingRatio` (below 1 swings past the end).

</details>

#### GlassLayerGroup

Pieces that belong together share one light and copies of the screen, and their shadows never fall on each other.

<details>
<summary>Code and options</summary>

```dart
const GlassLayerGroup(
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassSurface(child: Text('One')),
      GlassSurface(child: Text('Two')),
    ],
  ),
)
```

Options: `light`, `tierPolicy`, `shareBackdrop`. Set `shareBackdrop: false` if something else is painted between two pieces of the group, such as a card that only the later one floats over: the shared copy would not have it.

</details>

#### GlassMerge

Glass that comes closer than `spacing` flows into one shape, with one rim, one lens and one shadow. It is the counterpart of SwiftUI's `GlassEffectContainer`.

<details>
<summary>Code and options</summary>

```dart
GlassMerge(
  spacing: 24,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassSurface(child: Text('One')),
      SizedBox(width: 12),
      GlassSurface(draggable: true, child: Text('Two')),
    ],
  ),
)
```

Surfaces with the same `glassUnion` are one shape even when they are far apart: the box around them, with the corners of the first.

```dart
GlassSurface(glassUnion: 'zoom', child: minus)
GlassSurface(glassUnion: 'zoom', child: plus)
```

Options: `spacing`, `spec`, `tint`, `thickness`, `tierPolicy`.

- The merged glass has the look of `GlassMerge.spec`. Of each surface only its shape, tint, `presence` and content count.
- Up to 12 shapes merge, further ones are drawn on their own.
- Turned surfaces merge by the box around them. Waves and `hoverLens` are left out.
- Put a scroll view around it, not inside it.
- Without a glass shader (high contrast, low power, or the web without a `GlassScene`) every surface is drawn on its own.
- Its copy of the screen is its own: it is not shared with a `GlassLayerGroup`.

</details>

#### Morphing

Inside a `GlassMerge`, a surface that appears grows out of a neighbour within the spacing, one that goes melts back into it, and one that jumps elsewhere flows there. Without a neighbour it materializes. It is driven by springs, can turn round half way, and is instant with animations turned off.

<details>
<summary>Code and options</summary>

```dart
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
)
```

`glassId` says who a surface is when the tree around it changes. `glassTransition` is `matchedGeometry` (the default), `materialize` or `identity`. A move of less than 32 logical pixels in one frame, such as a drag or a scroll, is followed at once. The content of a surface that was removed goes at once; its glass melts.

</details>

#### GlassLight

The light on the rim can come from anywhere, and can go round.

<details>
<summary>Code and options</summary>

```dart
GlassLayerGroup(
  light: light, // GlassLight(angleDegrees: 325, spin: 45), kept in a State.
  child: const GlassSurface(child: Text('Moving light')),
)
```

Options: `angleDegrees` (clockwise from above), `spin` (degrees per second), `lean`.

</details>

#### GlassScene

On the web and with Skia, glass bends what is given to it as the `background` of a scene. With Impeller it reads the live screen.

<details>
<summary>Code and options</summary>

```dart
GlassScene(
  background: Image.asset('assets/sea.webp', fit: BoxFit.cover),
  child: const Center(child: GlassSurface(child: Text('Hello'))),
)
```

In a scene without Impeller, glass sees `background` only, not other widgets behind it.

</details>

## When to use glass

- Use it for controls and navigation that float above content, not for the content itself.
- Do not put glass on glass.
- Use clear glass only over rich pictures.
- Show only a few pieces at once.
- Keep colour for the main action.

## Accessibility

- With the system's high contrast setting, glass becomes a solid surface with a clear border.
- Flutter has no flag for reduced transparency. Offer your own setting and pass it in:

```dart
const GlassLayerGroup(
  tierPolicy: GlassTierPolicy(lowPowerMode: true),
  child: GlassSurface(child: Text('Solid and easy to read')),
)
```

- With animations turned off in the system, the light stops turning, glass does not float or stretch, and the controls, sheets, menus, alerts and toasts change without motion.
- Controls have semantics. Buttons, chips, tabs, segments and the switch work with Enter or Space, the slider, stepper and page control with arrow keys. Escape closes menus, action sheets and toasts, chooses cancel in an alert, and clears a search bar.
- Text in tab labels and badges grows only up to a limit, so that it fits.

## Platforms and speed

Android, iOS, web, macOS, Windows and Linux. `GlassSurface` picks a renderer by itself.

| `GlassRendererTier` | When | What you get |
| --- | --- | --- |
| `impellerShader` | Impeller, such as on iOS and Android | The glass shader reads the live screen |
| `sceneShader` | Web and Skia, inside a `GlassScene` | The same shader, on a picture of the scene's `background` |
| `fastFallback` | No Impeller and no `GlassScene`, or the shader has not loaded | Backdrop blur, tint and a painted rim |
| `accessible` | High contrast or low power mode | A solid surface with a clear border |

Time to draw a frame while the background scrolls under the glass, all in one `GlassLayerGroup`:

| Pieces of glass | One blur each (before) | Shared (now) | Shared, with shadows |
| ---: | ---: | ---: | ---: |
| 30 | 8.2 ms | 0.9 ms | 1.2 ms |
| 120 | 33.3 ms | 6.2 ms | 9.1 ms |

Median raster time on a MacBook with M5 Pro, Impeller, profile build, 1200 by 800 at 2x. A phone is slower.
While nothing moves, no frame is drawn.

A copy of the screen and a blur for every piece is what costs. Put pieces that belong together into a `GlassLayerGroup`. More in [how it works](https://github.com/alisinaee/liquid_glass_design/blob/main/doc/how-it-works.md).

## Live examples

- [Gallery](https://alisinaee.github.io/liquid_glass_design/): every component, with code to copy.
- [Portfolio](https://alisinaee.github.io/liquid_glass_design/portfolio/): a whole site built with the package.

Their code is in [`example/`](https://github.com/alisinaee/liquid_glass_design/tree/main/example), and more recipes are in [example.md](https://github.com/alisinaee/liquid_glass_design/blob/main/example/example.md).

## Limits

- On the web and Skia, glass does not see widgets that lie between `background` and the glass.
- With Impeller, do not put glass into an `Opacity`. Use `presence`.
- Transforms with perspective are not followed.
- The rim is never clearer than about half of the blur in the middle.
- Glass does not merge or morph yet.
- It has not been tried on real phones yet.

## Troubleshooting

| Problem | Reason |
| --- | --- |
| Only blur on the web | There is no `GlassScene` around the glass |
| Only blur in sheets, menus or alerts on the web | The `GlassScene` is below the `Navigator`. Put it into `MaterialApp.builder` |
| Only blur in the first frame | `GlassShaderRegistry.load()` was not awaited before `runApp` |
| A widget behind the glass is missing | With a `GlassScene`, only `background` is seen. With Impeller, see `shareBackdrop` |
| Glass turns black or loses what is behind it | It is inside an `Opacity`. Use `presence` |
| A solid surface instead of glass | High contrast or low power mode is on |
| Dark components in a light app | There is no `AppleTheme` with `AppleThemeData.light()` |

## Contributing

Issues and pull requests are welcome: see [CONTRIBUTING.md](https://github.com/alisinaee/liquid_glass_design/blob/main/CONTRIBUTING.md). `flutter test` covers the renderer choice, the solid surface, taps, keyboard and semantics, the group light and shadows, placement, pulling, the optical values, springs, corners and the widgets.

More of my packages: [alisinaee.github.io/packages](https://alisinaee.github.io/packages/).

## Licence

[MIT](https://github.com/alisinaee/liquid_glass_design/blob/main/LICENSE).
