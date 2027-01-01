# liquid_glass_design

Adaptive 3-tier Liquid Glass rendering engine and Apple HIG design system for Flutter.

## Features

- **3-Tier Adaptive Rendering Engine**
  - **Tier 1 (`impellerShader`)**: Live `ImageFilter.shader` superellipse SDF refraction, bevel lighting, directional & far-side specular rims, bounded chromatic dispersion, thickness tinting, and subtle grain dithering.
  - **Tier 2 (`fastFallback`)**: GPU-light `BackdropFilter` blur paired with a procedural specular rim, tint, and hairline `CustomPainter` for Skia, Web, Windows, and Linux.
  - **Tier 3 (`accessible`)**: Zero-blur, high-contrast semantic Apple surface with crisp `1 / devicePixelRatio` hairline borders meeting WCAG AA (`>= 4.5:1`) contrast.
- **Continuous Superellipse Geometry**: `SuperellipsePath` and `SuperellipseBorder` (`OutlinedBorder`) with tunable `cornerExponent` (`2.0` circle to `5.0` continuous squircle).
- **Analytical Damped Springs**: Frame-rate-independent `GlassSpring` (`Simulation` subclass) plus hyperbolic `rubberBand` drag resistance.
- **Apple HIG Design Tokens**: `AppleTheme` / `AppleThemeData` (`light`, `dark`, `resWeb`), `AppleColorScheme`, `AppleTypography`, `AppleSpacing`, `AppleRadii`, and `AppleMotion`.
- **Core Component Library**: `GlassButton` (`prominent`, `regular`, `tinted`, `icon`), `GlassSegmentedControl`, `GlassSwitch`, `GlassSlider`, `GlassTabBar`, `GlassNavigationBar`, `SliverGlassNavigationBar`, `GlassContextMenu`, `GlassPopover`, `showGlassSheet`, `GlassSidebar`, and `GlassSplitView`.

## Example Showcase (Portfolio + Glass Inspector)

The [`example/`](example/) app recreates Ali Sinaee's portfolio (`alisinaee.github.io`) in pure Flutter with four views:

- **Site**: Hero, About, `pub.dev` Packages, filterable Work timeline, Open-Source Projects, Skills, and Contact.
- **Lab (Glass Inspector)**: Live Tier 1 / Tier 2 / Tier 3 switcher, optical presets, blur/refraction/rim/tint sliders, light/dark toggle, draggable glass sample, and live FPS readout.
- **Paper**: Clean editorial resume layout.
- **Kit**: Interactive gallery of every `liquid_glass_design` component.

```bash
cd example
flutter pub get
flutter run -d chrome
```

## Getting Started

```yaml
dependencies:
  liquid_glass_design: ^0.1.0
```

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

class Example extends StatelessWidget {
  const Example({super.key});

  @override
  Widget build(BuildContext context) {
    return AppleTheme(
      data: AppleThemeData.resWeb(),
      child: GlassLayerGroup(
        child: GlassSurface(
          spec: GlassOpticalSpec.iosRegular,
          borderRadius: 32,
          padding: const EdgeInsets.all(24),
          child: const Text('Hello Liquid Glass'),
        ),
      ),
    );
  }
}
```

## License

MIT — Copyright (c) 2026 Ali Sinaee.
