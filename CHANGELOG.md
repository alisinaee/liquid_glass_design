## 0.1.0

- Initial scaffold of the `hig_glass` 3-tier adaptive rendering engine (`GlassRendererTier`, `GlassTierPolicy`, `GlassOpticalSpec`, `GlassShaderRegistry`, `GlassLayerGroup`, `GlassSurface`).
- Added canonical `shaders/liquid_glass.frag` superellipse SDF shader with bevel refraction, bounded chromatic dispersion, specular rim lighting, thickness tinting, and grain dithering.
- Added continuous superellipse geometry (`SuperellipsePath`, `SuperellipseBorder`).
- Added analytical damped spring solver (`GlassSpring`) and `rubberBand` helper.
- Added Apple HIG design tokens (`AppleColorScheme`, `AppleTypography`, `AppleSpacing`, `AppleRadii`, `AppleMotion`, `AppleThemeData`, `AppleTheme`).
