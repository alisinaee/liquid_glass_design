# Changelog

## 0.1.0

- Initial release of `liquid_glass_design`:
  - **3-tier adaptive rendering engine**: `GlassRendererTier`, `GlassTierPolicy`, `GlassOpticalSpec` (with `resWebDefault`, `iosRegular`, `iosClear`, `frosted`, `droplet` presets), `GlassShaderRegistry`, `GlassLayerGroup`, and `GlassSurface`.
  - **Impeller fragment shader**: `shaders/liquid_glass.frag` with continuous superellipse SDF, bevel refraction, directional and far-side specular rim lighting, bounded chromatic dispersion, tint thickness, and subtle grain dithering.
  - **Geometry & motion**: `SuperellipsePath`, `SuperellipseBorder`, `GlassSpring`, and `rubberBand`.
  - **Apple HIG design tokens**: `AppleTheme`, `AppleThemeData` (`light`, `dark`, `resWeb`), `AppleColorScheme` (with WCAG contrast helper), `AppleTypography`, `AppleSpacing`, `AppleRadii`, and `AppleMotion`.
  - **Core component library**: `GlassButton`, `GlassSegmentedControl`, `GlassSwitch`, `GlassSlider`, `GlassTabBar`, `GlassNavigationBar`, `SliverGlassNavigationBar`, `GlassContextMenu`, `GlassPopover`, `showGlassSheet`, `GlassSidebar`, and `GlassSplitView`.
  - **Showcase example app**: Flutter clone of `alisinaee.github.io` with Site, Lab (Glass Inspector with live tier switcher & FPS readout), Paper (editorial resume), and Kit (interactive component playground).
