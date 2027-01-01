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
  <img src="https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/home.webp" alt="The first page of the demo, a portfolio site with glass panes and a glass dock" width="800">
</p>

<p align="center">
  <b><a href="https://alisinaee.github.io/liquid_glass_design/">Try the live demo</a></b>
  &nbsp;&middot;&nbsp;
  <b><a href="https://github.com/alisinaee/liquid_glass_design/blob/main/example/example.md">Copy a recipe</a></b>
  &nbsp;&middot;&nbsp;
  <b><a href="https://github.com/alisinaee/liquid_glass_design/blob/main/doc/how-it-works.md">How it works</a></b>
  &nbsp;&middot;&nbsp;
  <b><a href="https://alisinaee.github.io/packages/">More Flutter packages</a></b>
</p>

## Why

A blur with a tint looks like frosted plastic. Glass also bends light at its edge.

| | `BackdropFilter` with a tint | With this package |
| --- | --- | --- |
| The edge | Flat | Bends what lies behind, and splits its colours |
| Light | None | On the rim, from one direction |
| Shadow | Your own | A wide one and a contact one |
| Web and Skia | Blur only | Bends light inside a `GlassScene` |

The package also has a glass button, tab bar, navigation bar, segmented control, sheet, popover, context menu and sidebar, a switch, a slider, and design tokens in the style of Apple. It is not affiliated with Apple.

## Contents

- [Quick start](#quick-start)
- [Renderers](#renderers)
- [Recipes](#recipes)
- [Options](#options)
- [Limits](#limits)
- [Troubleshooting](#troubleshooting)
- [What is tested](#what-is-tested)

## Quick start

It needs Flutter 3.41 or newer. Older versions cannot blur and bend in one backdrop filter correctly, and cannot sample a picture smoothly in a shader.

```bash
flutter pub add liquid_glass_design
```

```dart
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlassShaderRegistry.load(); // Real glass in the first frame.
  runApp(
    const MaterialApp(
      home: Scaffold(
        body: Center(
          child: GlassSurface(
            padding: EdgeInsets.all(24),
            child: Text('Hello'),
          ),
        ),
      ),
    ),
  );
}
```

Put something colourful behind it. Glass on a plain background has little to bend.

## Renderers

`GlassSurface` picks one of four by itself.

| `GlassRendererTier` | When | What you get |
| --- | --- | --- |
| `impellerShader` | Impeller: iOS, Android, macOS with Impeller | The glass shader reads the live screen |
| `sceneShader` | Web and Skia, inside a `GlassScene` | The same shader, on a picture of the scene's `background` |
| `fastFallback` | No Impeller and no `GlassScene`, or the shader has not loaded | Backdrop blur, tint and a painted rim |
| `accessible` | High contrast, or low power mode | A solid surface with a clear border |

## Recipes

### Bend light on the web

```dart
GlassScene(
  background: const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xFF0EA5E9), Color(0xFF7C3AED)]),
    ),
  ),
  child: const Center(
    child: GlassSurface(padding: EdgeInsets.all(24), child: Text('Hello')),
  ),
)
```

Glass in a `GlassScene` sees `background` only.

### Move the light

```dart
GlassLayerGroup(
  light: GlassLight(angleDegrees: 325, spin: 90), // Degrees per second.
  child: const Column(
    children: [
      GlassSurface(child: SizedBox(width: 240, height: 100)),
      SizedBox(height: 16),
      GlassSurface(child: SizedBox(width: 240, height: 100)),
    ],
  ),
)
```

A group shares one light and draws all shadows before the glass. Keep the `GlassLight` in your state if the widget rebuilds often.

### Appear and disappear

```dart
TweenAnimationBuilder<double>(
  tween: Tween(end: visible ? 1 : 0),
  duration: const Duration(milliseconds: 400),
  builder: (context, presence, child) =>
      GlassSurface(presence: presence, child: child!),
  child: const SizedBox(width: 240, height: 100),
)
```

The glass comes and goes by its lens. `presence` does not fade `child`.

### Glass you can pull

```dart
GlassSurface(
  draggable: true,
  hoverScale: 0.02,
  onPressed: () {},
  semanticsLabel: 'Play',
  child: const SizedBox(width: 120, height: 120),
)
```

It stretches like jelly and swings back.

### Your own look

```dart
GlassSurface(
  spec: GlassOpticalSpec.iosClear.copyWith(blurSigma: 6, edgeBend: 100),
  borderRadius: 24,
  child: const SizedBox(width: 240, height: 100),
)
```

The presets are `resWebDefault`, `iosRegular`, `iosClear`, `frosted` and `droplet`. Every value can be changed.

### Accessibility

```dart
const GlassLayerGroup(
  tierPolicy: GlassTierPolicy(lowPowerMode: true),
  child: GlassSurface(child: Text('Solid and easy to read')),
)
```

High contrast switches to the solid surface by itself. Low power mode is your own setting: pass it in. With animations turned off in the system, the light stops turning.

## Options

| `GlassSurface` option | What it does |
| --- | --- |
| `spec` | The look |
| `borderRadius` | Continuous corners |
| `presence` | How far it has appeared, 0 to 1 |
| `draggable`, `stretch` | Pull it like jelly |
| `hoverShift`, `hoverScale`, `hoverGlow`, `hoverLens` | React to the pointer |
| `float` | Floats up and down |
| `thickness` | Give neighbours the same value so they bend alike |
| `onPressed`, `semanticsLabel` | Use it as a control |

## Limits

- On the web and Skia, glass does not see widgets that lie between `background` and the glass.
- With Impeller, do not put glass into an `Opacity`. Use `presence`.
- Transforms with perspective are not followed.
- The rim is never clearer than about half of the blur in the middle.
- It has not been tried on real phones yet.
- The look is inspired by Apple's Liquid Glass. It does not claim to match it, and the package is not affiliated with Apple.

## Troubleshooting

| Problem | Reason |
| --- | --- |
| Only blur on the web | There is no `GlassScene` around the glass |
| Only blur in the first frame | `GlassShaderRegistry.load()` was not awaited before `runApp` |
| A widget behind the glass is missing | With a `GlassScene`, only `background` is seen |
| Glass turns black or loses what is behind it | It is inside an `Opacity`. Use `presence` |
| A solid surface instead of glass | High contrast or low power mode is on |

## What is tested

Widget and unit tests cover the renderer choice, the accessible surface, taps, keyboard and semantics, the group light and shadows, placement under turned and scaled parents, pulling, the optical values, springs, corners and the widgets.

Not tested yet: real phones.

## Contributing and license

Issues and pull requests are welcome: see [CONTRIBUTING.md](https://github.com/alisinaee/liquid_glass_design/blob/main/CONTRIBUTING.md). MIT license.
