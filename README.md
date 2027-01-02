<h1 align="center">liquid_glass_design</h1>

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
  <a href="https://alisinaee.github.io/liquid_glass_design/"><img src="https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/hero-loop.webp" alt="A loupe of glass moves over the words Liquid Glass Design and bends the letters and the moving ribbon behind them" width="800"></a>
</p>

<p align="center"><b>Liquid Glass for Flutter: glass that bends what lies behind it, with bars, controls, menus and sheets to go with it.</b></p>

<p align="center">
  <b><a href="https://alisinaee.github.io/liquid_glass_design/">Live catalog</a></b> &middot;
  <b><a href="https://alisinaee.github.io/liquid_glass_design/#/playground">Playground</a></b> &middot;
  <b><a href="https://alisinaee.github.io/liquid_glass_design/#/examples">Examples</a></b>
</p>

- **Real refraction**, with Impeller and on the web (there inside a `GlassScene`).
- **Shared backdrop:** the glass of a `GlassLayerGroup` shares copies of the screen and one blur.
- **A whole kit**, with tokens in the style of Apple, and **no dependency** besides Flutter.

It is inspired by Apple's Liquid Glass. It does not claim to match it, and it is not affiliated with Apple.

[Quick start](#quick-start) · [Catalog](#catalog) · [Components](#components) · [Playground](#playground) · [Example apps](#example-apps) · [Material](#the-material) · [Design guide](#design-guide) · [Accessibility](#accessibility) · [Platforms and speed](#platforms-and-speed) · [Compare](#how-it-compares) · [Limits](#limits)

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

Put something colourful behind the glass. On a plain background it has little to bend. Without an `AppleTheme` the components use the dark one. More recipes are in [example.md](https://github.com/alisinaee/liquid_glass_design/blob/main/example/example.md).

<!-- catalog: begin (written by example/tool/readme.dart) -->

## Catalog

Every picture opens the live page of the component.

**Material**

| | | | |
| --- | --- | --- | --- |
| [![GlassSurface](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/surface.webp)](https://alisinaee.github.io/liquid_glass_design/#/surface)<br>GlassSurface | [![GlassTilt](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/tilt.webp)](https://alisinaee.github.io/liquid_glass_design/#/tilt)<br>GlassTilt | [![Neon](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/neon.webp)](https://alisinaee.github.io/liquid_glass_design/#/neon)<br>Neon | [![GlassEffect](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/glass-effect.webp)](https://alisinaee.github.io/liquid_glass_design/#/glass-effect)<br>GlassEffect |
| [![GlassOpticalSpec](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/variants.webp)](https://alisinaee.github.io/liquid_glass_design/#/variants)<br>GlassOpticalSpec | [![Tint](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/tint.webp)](https://alisinaee.github.io/liquid_glass_design/#/tint)<br>Tint | [![SuperellipseBorder](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/corners.webp)](https://alisinaee.github.io/liquid_glass_design/#/corners)<br>SuperellipseBorder | [![GlassConcentricRectangle](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/concentric.webp)](https://alisinaee.github.io/liquid_glass_design/#/concentric)<br>GlassConcentricRectangle |
| [![GlassSpring](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/springs.webp)](https://alisinaee.github.io/liquid_glass_design/#/springs)<br>GlassSpring | [![GlassLayerGroup](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/layer-group.webp)](https://alisinaee.github.io/liquid_glass_design/#/layer-group)<br>GlassLayerGroup | [![GlassMerge](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/merge.webp)](https://alisinaee.github.io/liquid_glass_design/#/merge)<br>GlassMerge | [![Morphing](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/morph.webp)](https://alisinaee.github.io/liquid_glass_design/#/morph)<br>Morphing |
| [![GlassLight](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/light.webp)](https://alisinaee.github.io/liquid_glass_design/#/light)<br>GlassLight | [![GlassScene](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/scene.webp)](https://alisinaee.github.io/liquid_glass_design/#/scene)<br>GlassScene | [![GlassBackgroundExtension](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/background-extension.webp)](https://alisinaee.github.io/liquid_glass_design/#/background-extension)<br>GlassBackgroundExtension |  |

**Bars**

| | | | |
| --- | --- | --- | --- |
| [![GlassNavigationBar](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/navigation-bar.webp)](https://alisinaee.github.io/liquid_glass_design/#/navigation-bar)<br>GlassNavigationBar | [![SliverGlassNavigationBar](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/sliver-navigation-bar.webp)](https://alisinaee.github.io/liquid_glass_design/#/sliver-navigation-bar)<br>SliverGlassNavigationBar | [![GlassTabBar](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/tab-bar.webp)](https://alisinaee.github.io/liquid_glass_design/#/tab-bar)<br>GlassTabBar | [![GlassToolbar](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/toolbar.webp)](https://alisinaee.github.io/liquid_glass_design/#/toolbar)<br>GlassToolbar |
| [![GlassButtonGroup](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/button-group.webp)](https://alisinaee.github.io/liquid_glass_design/#/button-group)<br>GlassButtonGroup | [![GlassSidebar](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/sidebar.webp)](https://alisinaee.github.io/liquid_glass_design/#/sidebar)<br>GlassSidebar | [![GlassSplitView](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/split-view.webp)](https://alisinaee.github.io/liquid_glass_design/#/split-view)<br>GlassSplitView | [![GlassInspector](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/inspector.webp)](https://alisinaee.github.io/liquid_glass_design/#/inspector)<br>GlassInspector |
| [![GlassScrollEdge](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/scroll-edge.webp)](https://alisinaee.github.io/liquid_glass_design/#/scroll-edge)<br>GlassScrollEdge |  |  |  |

**Buttons and controls**

| | | | |
| --- | --- | --- | --- |
| [![GlassButton](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/button.webp)](https://alisinaee.github.io/liquid_glass_design/#/button)<br>GlassButton | [![GlassChip](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/chip.webp)](https://alisinaee.github.io/liquid_glass_design/#/chip)<br>GlassChip | [![GlassSegmentedControl](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/segmented-control.webp)](https://alisinaee.github.io/liquid_glass_design/#/segmented-control)<br>GlassSegmentedControl | [![GlassSlider](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/slider.webp)](https://alisinaee.github.io/liquid_glass_design/#/slider)<br>GlassSlider |
| [![GlassSwitch](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/switch.webp)](https://alisinaee.github.io/liquid_glass_design/#/switch)<br>GlassSwitch | [![GlassStepper](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/stepper.webp)](https://alisinaee.github.io/liquid_glass_design/#/stepper)<br>GlassStepper | [![GlassPageControl](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/page-control.webp)](https://alisinaee.github.io/liquid_glass_design/#/page-control)<br>GlassPageControl | [![GlassProgress](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/progress.webp)](https://alisinaee.github.io/liquid_glass_design/#/progress)<br>GlassProgress |
| [![GlassGauge](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/gauge.webp)](https://alisinaee.github.io/liquid_glass_design/#/gauge)<br>GlassGauge | [![GlassBadge](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/badge.webp)](https://alisinaee.github.io/liquid_glass_design/#/badge)<br>GlassBadge | [![GlassPicker](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/picker.webp)](https://alisinaee.github.io/liquid_glass_design/#/picker)<br>GlassPicker | [![GlassDatePicker](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/date-picker.webp)](https://alisinaee.github.io/liquid_glass_design/#/date-picker)<br>GlassDatePicker |
| [![GlassColorPicker](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/color-picker.webp)](https://alisinaee.github.io/liquid_glass_design/#/color-picker)<br>GlassColorPicker |  |  |  |

**Menus and overlays**

| | | | |
| --- | --- | --- | --- |
| [![GlassMenuButton](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/menu-button.webp)](https://alisinaee.github.io/liquid_glass_design/#/menu-button)<br>GlassMenuButton | [![GlassContextMenu](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/context-menu.webp)](https://alisinaee.github.io/liquid_glass_design/#/context-menu)<br>GlassContextMenu | [![GlassPopover](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/popover.webp)](https://alisinaee.github.io/liquid_glass_design/#/popover)<br>GlassPopover | [![showGlassSheet](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/sheet.webp)](https://alisinaee.github.io/liquid_glass_design/#/sheet)<br>showGlassSheet |
| [![showGlassAlert](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/alert.webp)](https://alisinaee.github.io/liquid_glass_design/#/alert)<br>showGlassAlert | [![showGlassActionSheet](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/action-sheet.webp)](https://alisinaee.github.io/liquid_glass_design/#/action-sheet)<br>showGlassActionSheet | [![showGlassToast](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/toast.webp)](https://alisinaee.github.io/liquid_glass_design/#/toast)<br>showGlassToast |  |

**Input and content**

| | | | |
| --- | --- | --- | --- |
| [![GlassSearchBar](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/search-bar.webp)](https://alisinaee.github.io/liquid_glass_design/#/search-bar)<br>GlassSearchBar | [![GlassTextField](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/text-field.webp)](https://alisinaee.github.io/liquid_glass_design/#/text-field)<br>GlassTextField | [![GlassSecureField](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/secure-field.webp)](https://alisinaee.github.io/liquid_glass_design/#/secure-field)<br>GlassSecureField | [![GlassTextEditor](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/text-editor.webp)](https://alisinaee.github.io/liquid_glass_design/#/text-editor)<br>GlassTextEditor |
| [![GlassCard](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/card.webp)](https://alisinaee.github.io/liquid_glass_design/#/card)<br>GlassCard | [![GlassListSection](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/list.webp)](https://alisinaee.github.io/liquid_glass_design/#/list)<br>GlassListSection | [![GlassDisclosureGroup](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/disclosure-group.webp)](https://alisinaee.github.io/liquid_glass_design/#/disclosure-group)<br>GlassDisclosureGroup | [![GlassSwipeActions](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/swipe-actions.webp)](https://alisinaee.github.io/liquid_glass_design/#/swipe-actions)<br>GlassSwipeActions |
| [![GlassContentUnavailable](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/content-unavailable.webp)](https://alisinaee.github.io/liquid_glass_design/#/content-unavailable)<br>GlassContentUnavailable |  |  |  |

## Components

The snippets use your own values and callbacks, such as `index` or `save`. All properties and live controls are on the page of each component.

### Material

| Component | What it is | Main properties | Apple | |
| --- | --- | --- | --- | --- |
| **GlassSurface** | Glass that bends what lies behind it. | `child`, `borderRadius`, `padding`, `tint` | glassEffect(_:in:) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/surface) |
| **GlassTilt** | Glass that turns in space. | `maxAngle`, `perspective`, `lift`, `press` | No system API | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/tilt) |
| **Neon** | Tubes of light that glow on the glass. | `NeonText.text`, `NeonText.style`, `NeonText.color`, `NeonText.intensity` | No system API | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/neon) |
| **GlassEffect** | SwiftUI’s glassEffect, by name. | `child`, `glass`, `shape`, `padding` | glassEffect(_:in:), Glass | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/glass-effect) |
| **GlassOpticalSpec** | Regular, clear, frosted and droplet. | `blurSigma`, `edgeBend`, `tint`, `rimStrength` | Glass.regular, Glass.clear | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/variants) |
| **Tint** | Colour in the glass, still see-through. | `tint`, `spec`, `borderRadius`, `child` | Glass.tint(_:) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/tint) |
| **SuperellipseBorder** | Continuous corners that never kink. | `radius`, `cornerExponent`, `side` | RoundedRectangle(style: .continuous) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/corners) |
| **GlassConcentricRectangle** | Corners that share one centre. | `inset`, `minimum`, `color`, `child` | ConcentricRectangle, containerShape | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/concentric) |
| **GlassSpring** | Damped springs for all movement. | `start`, `end`, `velocity`, `frequency` | Spring, .spring(response:dampingFraction:) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/springs) |
| **GlassLayerGroup** | One light and one shadow pass for many. | `child`, `light`, `shareBackdrop`, `tierPolicy` | GlassEffectContainer | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/layer-group) |
| **GlassMerge** | Close pieces flow into one shape. | `spacing`, `spec`, `tint`, `thickness` | GlassEffectContainer, glassEffectUnion | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/merge) |
| **Morphing** | Glass grows out of its neighbour. | `glassId`, `glassTransition`, `glassUnion`, `child` | glassEffectID, GlassEffectTransition | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/morph) |
| **GlassLight** | Rim light from any side, or going round. | `angleDegrees`, `spin` | None: the system lights its glass itself | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/light) |
| **GlassScene** | Gives glass a background to bend. | `background`, `child` | None: Apple platforms read the live screen | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/scene) |
| **GlassBackgroundExtension** | A picture that runs on under the bars. | `child`, `extent`, `blurSigma` | backgroundExtensionEffect() | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/background-extension) |

<details>
<summary>Code: Material</summary>

```dart
GlassSurface(borderRadius: 40, padding: const EdgeInsets.all(24), child: const Text('Glass'))
// GlassTilt
GlassCard(tilt: GlassTilt.card, child: const GlassDepth(z: 32, child: Text('Aurora')))
// Neon
GlassGlowScope(
  child: Column(
    children: [
      NeonText('Open late', style: const TextStyle(fontSize: 40)),
      NeonIcon(Icons.favorite, semanticLabel: 'Heart'), const GlassCard(child: Text('Lit by neon')),
    ]))
// GlassEffect
const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.tint(const Color(0x660A84FF)).interactive(),
  shape: const GlassShape.roundedRectangle(20), padding: const EdgeInsets.all(16),
)
// GlassOpticalSpec
GlassSurface(
  spec: GlassOpticalSpec.iosClear, // or iosRegular, frosted, droplet
  child: const SizedBox(width: 132, height: 72),
)
// Tint
GlassSurface(tint: const Color(0xFF007AFF).withValues(alpha: 0.75), child: const Text('Blue'))
// SuperellipseBorder
Container(
  decoration: const ShapeDecoration(
    color: Color(0x14FFFFFF), shape: SuperellipseBorder(radius: 36),
  ))
// GlassConcentricRectangle
const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 240, height: 160, child: GlassConcentricRectangle(inset: 10, color: Color(0x330A84FF)),
  ))
// GlassSpring
// Glass that can be pulled:
GlassSurface(draggable: true, stretch: 1.6, child: const Text('Pull me'));
// A spring for your own motion:
controller.animateWith(GlassSpring(start: controller.value, end: 1, dampingRatio: 0.8));
GlassLayerGroup(
  child: Row(
    children: const [
      GlassSurface(child: Text('One')), SizedBox(width: 10), GlassSurface(child: Text('Two')),
    ]))
GlassMerge(
  spacing: 28, // closer than this, glass flows together
  child: Row(
    children: const [
      GlassSurface(glassUnion: 'zoom', child: Text('One')), SizedBox(width: 10),
      GlassSurface(draggable: true, child: Text('Two')),
    ]))
// Morphing
GlassMerge(
  spacing: 24,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (open)
        const GlassSurface(glassId: 'photo', child: Icon(Icons.photo)),
      GlassSurface(
        glassId: 'toggle', onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      )]))
// GlassLight
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 45);
return GlassLayerGroup(light: light, child: const GlassSurface(child: Text('Moving light')));
GlassScene(
  background: Image.asset('assets/sea.webp', fit: BoxFit.cover),
  child: const Center(child: GlassSurface(child: Text('Hello'))),
)
GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 88),
  child: const ColoredBox(color: Color(0xFF2563EB)),
)
```

</details>

### Bars

| Component | What it is | Main properties | Apple | |
| --- | --- | --- | --- | --- |
| **GlassNavigationBar** | A title, a way back and actions. | `title`, `leading`, `trailing`, `height` | NavigationStack toolbar | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/navigation-bar) |
| **SliverGlassNavigationBar** | A large title that shrinks on scroll. | `title`, `leading`, `trailing`, `expandedHeight` | .navigationBarTitleDisplayMode(.large) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/sliver-navigation-bar) |
| **GlassTabBar** | Floating tabs with a search button. | `items`, `currentIndex`, `onTap`, `searchIcon` | TabView, tabBarMinimizeBehavior | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/tab-bar) |
| **GlassToolbar** | Actions in separate groups of glass. | `children`, `spec`, `enableHaptics` | ToolbarItemGroup, ToolbarSpacer | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/toolbar) |
| **GlassButtonGroup** | Related actions on one capsule. | `items`, `axis`, `spec`, `enableHaptics` | ControlGroup | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/button-group) |
| **GlassSidebar** | Navigation at the side, easy to hide. | `child`, `width`, `collapsed`, `padding` | NavigationSplitView sidebar | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/sidebar) |
| **GlassSplitView** | A glass sidebar beside its content. | `sidebar`, `detail`, `sidebarWidth`, `sidebarCollapsed` | NavigationSplitView | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/split-view) |
| **GlassInspector** | Details beside, or as a sheet. | `isPresented`, `onDismiss`, `child`, `inspector` | inspector(isPresented:content:) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/inspector) |
| **GlassScrollEdge** | Content fades out under floating bars. | `child`, `top`, `bottom`, `color` | scrollEdgeEffectStyle(_:for:) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/scroll-edge) |

<details>
<summary>Code: Bars</summary>

```dart
GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(
    onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back),
  ),
  trailing: GlassPressable(
    onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz),
  ))
// SliverGlassNavigationBar
CustomScrollView(
  slivers: [
    const SliverGlassNavigationBar(title: Text('Inbox')),
    SliverList.builder(itemBuilder: (context, i) => Text('Message $i')),
  ])
GlassTabBar(
  items: const [
    GlassTabItem(label: 'Home', icon: Icon(Icons.home)),
    GlassTabItem(label: 'Library', icon: Icon(Icons.library_music)),
  ],
  currentIndex: index, onTap: (i) => setState(() => index = i), minimized: scrollingDown,
  accessory: const Text('Morning light'), searchIcon: const Icon(Icons.search),
  onSearchTap: openSearch,
)
GlassToolbar(
  children: [
    GlassToolbarGroup([
      GlassToolbarItem(onPressed: back, icon: const Icon(Icons.arrow_back), semanticsLabel: 'Back'),
    ]),
    const GlassToolbarSpacer.flexible(),
    GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done')]),
  ])
GlassButtonGroup(
  items: [
    GlassToolbarItem(onPressed: bold, icon: const Icon(Icons.format_bold), semanticsLabel: 'Bold'),
    GlassToolbarItem(
      onPressed: italic, icon: const Icon(Icons.format_italic), semanticsLabel: 'Italic',
    )])
GlassSidebar(width: 220, collapsed: hidden, child: Column(children: rows))
GlassSplitView(
  sidebar: Column(children: rows), detail: NoteView(note: current), sidebarCollapsed: hidden,
)
GlassInspector(
  isPresented: open, onDismiss: () => setState(() => open = false),
  inspector: const Text('Details'), child: const Text('Document'),
)
GlassScrollEdge(top: 80, bottom: 96, child: ListView(children: rows))
```

</details>

### Buttons and controls

| Component | What it is | Main properties | Apple | |
| --- | --- | --- | --- | --- |
| **GlassButton** | Four weights, from prominent to icon. | `onPressed`, `child`, `variant`, `accentColor` | Button with .buttonStyle(.glass) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/button) |
| **GlassChip** | A small capsule to filter or choose. | `label`, `icon`, `selected`, `onPressed` | Toggle with .toggleStyle(.button) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/chip) |
| **GlassSegmentedControl** | One of a few views, with a sliding pill. | `children`, `groupValue`, `onValueChanged`, `padding` | Picker with .pickerStyle(.segmented) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/segmented-control) |
| **GlassSlider** | A value along a track. | `value`, `onChanged`, `min`, `max` | Slider | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/slider) |
| **GlassSwitch** | On or off, at once. | `value`, `onChanged`, `activeColor`, `semanticsLabel` | Toggle | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/switch) |
| **GlassStepper** | One step down or up. | `value`, `onChanged`, `semanticsLabel`, `min` | Stepper | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/stepper) |
| **GlassPageControl** | Which of a few pages is shown. | `count`, `currentIndex`, `onChanged`, `semanticsLabel` | UIPageControl | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/page-control) |
| **GlassProgress** | A bar or a ring for work that runs. | `value`, `color`, `thickness`, `size` | ProgressView | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/progress) |
| **GlassGauge** | A value in a range, as a ring or bar. | `value`, `label`, `min`, `max` | Gauge | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/gauge) |
| **GlassBadge** | A count, word or dot on a corner. | `child`, `count`, `label`, `color` | .badge(_:) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/badge) |
| **GlassPicker** | One of several, as a menu or a wheel. | `options`, `value`, `onChanged`, `semanticsLabel` | Picker, pickerStyle | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/picker) |
| **GlassDatePicker** | A day, a time or both. | `value`, `onChanged`, `mode`, `style` | DatePicker | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/date-picker) |
| **GlassColorPicker** | A colour by swatch, spectrum or sliders. | `color`, `onChanged`, `semanticsLabel`, `style` | ColorPicker | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/color-picker) |

<details>
<summary>Code: Buttons and controls</summary>

```dart
GlassButton(onPressed: save, child: const Text('Save'))
GlassChip(label: 'Music', selected: music, onPressed: () => setState(() => music = !music))
GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')}, groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
)
GlassSlider(value: volume, onChanged: (v) => setState(() => volume = v), semanticsLabel: 'Volume')
GlassSwitch(value: wifi, onChanged: (v) => setState(() => wifi = v), semanticsLabel: 'Wi-Fi')
GlassStepper(
  value: guests, max: 8, onChanged: (v) => setState(() => guests = v), semanticsLabel: 'Guests',
)
GlassPageControl(count: 5, currentIndex: page, onChanged: (i) => setState(() => page = i))
// GlassProgress
const Column(
  children: [
    GlassProgress.linear(value: 0.65),
    GlassProgress.circular(), // unknown wait
  ])
const GlassGauge.circular(value: 0.72, label: 'Battery')
GlassBadge(
  count: 3,
  child: GlassButton(
    variant: GlassButtonVariant.icon, semanticsLabel: 'Mail', onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ))
GlassPicker<int>(
  options: const {0: 'Daily', 1: 'Weekly', 2: 'Monthly'}, value: view,
  onChanged: (v) => setState(() => view = v), semanticsLabel: 'Repeat',
)
GlassDatePicker(
  value: due, onChanged: (v) => setState(() => due = v), style: GlassDatePickerStyle.graphical,
)
GlassColorPicker(
  color: colour, onChanged: (v) => setState(() => colour = v), semanticsLabel: 'Accent colour',
)
```

</details>

### Menus and overlays

| Component | What it is | Main properties | Apple | |
| --- | --- | --- | --- | --- |
| **GlassMenuButton** | A button that opens a menu beside it. | `items`, `child`, `semanticsLabel`, `menuWidth` | Menu | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/menu-button) |
| **GlassContextMenu** | The panel of a menu, placed by you. | `items`, `width`, `borderRadius`, `spec` | .contextMenu | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/context-menu) |
| **GlassPopover** | A small pane beside what it explains. | `context`, `builder`, `maxWidth`, `padding` | .popover(isPresented:) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/popover) |
| **showGlassSheet** | A short task over the screen. | `context`, `builder`, `desktopMaxWidth`, `barrierDismissible` | .sheet with presentationDetents | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/sheet) |
| **showGlassAlert** | A question that must be answered. | `context`, `title`, `message`, `actions` | .alert | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/alert) |
| **showGlassActionSheet** | Choices about one thing, with a way out. | `context`, `actions`, `title`, `message` | .confirmationDialog | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/action-sheet) |
| **showGlassToast** | A short note that leaves by itself. | `context`, `message`, `icon`, `actionLabel` | None: a notice of the app’s own | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/toast) |

<details>
<summary>Code: Menus and overlays</summary>

```dart
GlassMenuButton(
  semanticsLabel: 'More actions',
  items: [
    GlassMenuItem(label: 'Copy', onSelected: copy),
    GlassMenuItem(label: 'Delete', destructive: true, onSelected: delete),
  ],
  child: const Icon(Icons.more_horiz),
)
GlassContextMenu(
  items: [GlassMenuItem(label: 'Copy', icon: const Icon(Icons.copy), onSelected: copy)],
)
// GlassPopover
Builder(
  // The popover opens beside the widget of this context.
  builder: (context) => GlassButton(
    onPressed: () => showGlassPopover<void>(
      context: context, builder: (context) => const Text('48 of 64 GB are used.'),
    ),
    child: const Text('Storage'),
  ))
showGlassSheet<void>(context: context, builder: (context) => const PlaylistPicker());
// showGlassAlert
final bool? allow = await showGlassAlert<bool>(
  context: context, title: 'Allow notifications?',
  actions: const [
    GlassAlertAction(label: 'Cancel', value: false, role: GlassActionRole.cancel),
    GlassAlertAction(label: 'Allow', value: true, isDefault: true),
  ]);
showGlassActionSheet<void>(
  context: context, title: 'This photo',
  actions: [
    GlassAlertAction(label: 'Duplicate', onPressed: duplicate),
    GlassAlertAction(label: 'Delete photo', role: GlassActionRole.destructive, onPressed: delete),
  ]);
showGlassToast(
  context: context, message: 'Moved to Archive', icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo', onAction: undo,
);
```

</details>

### Input and content

| Component | What it is | Main properties | Apple | |
| --- | --- | --- | --- | --- |
| **GlassSearchBar** | A capsule to search in. | `placeholder`, `controller`, `onChanged`, `onSubmitted` | .searchable | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/search-bar) |
| **GlassTextField** | A line of text with hint and error. | `placeholder`, `errorText`, `prefix`, `keyboardType` | TextField | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/text-field) |
| **GlassSecureField** | A password with a button to see it. | `controller`, `placeholder`, `errorText`, `onChanged` | SecureField | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/secure-field) |
| **GlassTextEditor** | Several lines that grow as you write. | `controller`, `placeholder`, `errorText`, `onChanged` | TextEditor | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/text-editor) |
| **GlassCard** | A floating, pressable pane of content. | `child`, `padding`, `borderRadius`, `onPressed` | GroupBox on a glassEffect | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/card) |
| **GlassListSection** | Rows on one pane of glass. | `children`, `header`, `footer`, `spec` | List with .listStyle(.insetGrouped) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/list) |
| **GlassDisclosureGroup** | A row that unfolds its contents. | `title`, `children`, `leading`, `initiallyExpanded` | DisclosureGroup | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/disclosure-group) |
| **GlassSwipeActions** | Actions that a swipe brings out. | `child`, `leading`, `trailing`, `allowsFullSwipe` | swipeActions(edge:allowsFullSwipe:content:) | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/swipe-actions) |
| **GlassContentUnavailable** | What to show where nothing is. | `title`, `icon`, `description`, `actions` | ContentUnavailableView | [Try it live](https://alisinaee.github.io/liquid_glass_design/#/content-unavailable) |

<details>
<summary>Code: Input and content</summary>

```dart
GlassSearchBar(
  placeholder: 'Search songs', onChanged: (query) => setState(() => this.query = query),
)
GlassTextField(
  placeholder: 'Email', keyboardType: TextInputType.emailAddress,
  errorText: valid ? null : 'Enter an email address.',
)
const GlassSecureField(placeholder: 'Password')
const GlassTextEditor(placeholder: 'Write a note', minLines: 3)
GlassCard(onPressed: openAlbum, child: const Text('Sunset'))
GlassListSection(
  header: 'Network',
  children: [
    GlassListTile(
      title: 'Bluetooth', leading: const Icon(Icons.bluetooth), trailing: const Text('On'),
      showChevron: true, onTap: openBluetooth,
    )])
const GlassDisclosureGroup(title: 'Advanced', children: [Text('Proxy'), Text('DNS')])
GlassSwipeActions(
  trailing: [GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete)],
  child: const GlassListTile(title: 'Harbour at dusk'),
)
GlassContentUnavailable(
  title: 'No results', icon: const Icon(Icons.search),
  description: 'Check the spelling or try another word.',
  actions: [GlassButton(onPressed: undo, child: const Text('Clear search'))],
)
```

</details>

<!-- catalog: end -->

## Playground

[![The playground: glass over moving lines, with sliders for its values](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/playground.webp)](https://alisinaee.github.io/liquid_glass_design/#/playground)

In the [playground](https://alisinaee.github.io/liquid_glass_design/#/playground) you drag the glass, set every value of a `GlassOpticalSpec`, copy the code and share the address.

## Example apps

Small, complete apps with invented content. They run in the browser.

| [![Music player](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/app-music.webp)](https://alisinaee.github.io/liquid_glass_design/#/examples/music) | [![Control centre](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/app-control-centre.webp)](https://alisinaee.github.io/liquid_glass_design/#/examples/control-centre) | [![Maps](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/app-maps.webp)](https://alisinaee.github.io/liquid_glass_design/#/examples/maps) | [![Photos](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/app-photos.webp)](https://alisinaee.github.io/liquid_glass_design/#/examples/photos) |
| --- | --- | --- | --- |
| **Music player**<br>A mini player that grows into Now Playing. | **Control centre**<br>Tiles and sliders that stretch like rubber. | **Maps**<br>Streets bend through the route capsule. | **Photos**<br>A toolbar that adapts to what scrolls under it. |

A [portfolio site](https://alisinaee.github.io/liquid_glass_design/portfolio/) is one more example.

[![A portfolio site built with the package](https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/home.webp)](https://alisinaee.github.io/liquid_glass_design/portfolio/)

The code is in [`example/`](https://github.com/alisinaee/liquid_glass_design/tree/main/example): `flutter run` opens the catalog, `flutter run -t lib/portfolio.dart` the portfolio.

## The material

`GlassSurface` bends, blurs and tints what lies behind it, catches light on its rim and throws a shadow.

- **Looks:** `GlassOpticalSpec.iosRegular` for most controls, `iosClear` only over rich pictures, `frosted` where text must stay calm, `droplet` as a lens, and `resWebDefault`. Change any value with `copyWith`.
- **Tint:** with an alpha of 0.4 or more, text and icons in `child` that name no colour turn white or black. Check text over your own pictures.
- **Merging:** inside a `GlassMerge`, up to 12 shapes flow into one; further ones are drawn on their own. Put a scroll view around it, not inside it.
- **Groups:** set `shareBackdrop: false` on a `GlassLayerGroup` if something else is painted between two of its pieces.
- **Presence:** use `presence` to make glass appear, not `Opacity`.

### When to use glass

- Use it for controls and navigation that float above content, not for the content itself.
- Do not put glass on glass.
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

- With animations turned off in the system, the light stops turning, glass does not float or stretch, and controls and overlays change without motion.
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

On the web, build with `flutter build web --wasm`. The same pages of the example, in Chrome on the same MacBook, 1440 by 900 at 2x:

| Page | `--wasm` | Plain build |
| --- | ---: | ---: |
| Calendar | 60 fps | 60 fps |
| List of all components | 60 fps | 40 fps |
| Home, with many live stages | 60 fps | 16 fps |
| Studio film | 60 fps | 11 fps |

A browser that cannot run the WebAssembly build gets the plain one by itself, so keep pages with a lot of moving glass light.

## Design guide

The [design guide](https://github.com/alisinaee/liquid_glass_design/blob/main/doc/design-guide.md) shows what a piece of glass is made of, how it behaves and the rules that keep an interface clear. Every picture in it is drawn with this package.

<p align="center"><img src="https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/guide/01-anatomy.webp" alt="The layers of a piece of glass pulled apart: content, shadow, lens, rim and label" width="800"></p>

<p align="center"><img src="https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/guide/06-menu.webp" alt="A round glass button flows open into a menu and back" width="800"></p>

<p align="center"><img src="https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/guide/11-where.webp" alt="Do: glass for the tab bar and search button over a plain list. Don’t: a glass card for every row" width="800"></p>

## How it compares

Checked on 2 January 2027 against the README files of the others. The [full comparison](https://github.com/alisinaee/liquid_glass_design/blob/main/doc/comparison.md) has every detail, a list for SwiftUI, and says when another package is the better choice.

| | This package | [liquid_glass_widgets](https://pub.dev/packages/liquid_glass_widgets) | [liquid_glass_renderer](https://pub.dev/packages/liquid_glass_renderer) | [liquid_glass_easy](https://pub.dev/packages/liquid_glass_easy) | SwiftUI |
|---|---|---|---|---|---|
| Platforms | all six | all six | Android, iOS, macOS, web | all six | Apple only |
| Glass on the web | refraction, in a `GlassScene` | a lighter shader | blur only | refraction, in a `LiquidGlassView` | none |
| Widgets | over 40 | over 65 | the material only | about 12 | the whole system |
| Shapes that flow together | up to 12 | yes | up to 16 | up to 8 | yes |
| Morphs by id, as `glassEffectID` | yes | from a trigger | not stated | between contents | yes |
| Every value of the glass can be changed | yes | yes | yes | yes | no |
| Adapts to what lies behind | no | yes | not stated | yes | yes |
| Tuned against iOS | no | yes | yes | not stated | is iOS |
| Published speed measurements | not on a phone yet | yes | yes | not stated | |
| Dependencies besides Flutter | none | none | 9 | `meta` | |

## Limits

- On the web and Skia, glass does not see widgets that lie between `background` and the glass.
- With Impeller, do not put glass into an `Opacity`. Use `presence`.
- Transforms with perspective are not followed.
- The rim is never clearer than about half of the blur in the middle.
- Merged glass has one look, that of `GlassMerge.spec`; turned surfaces merge by the box around them.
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
