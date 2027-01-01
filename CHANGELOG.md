# Changelog

## 0.1.0

First release.

- `GlassSurface`: refraction on a rounded rim, a soft middle, colour dispersion, light on the rim, tint, two shadows and continuous corners. It can be pulled, react to the pointer, float and appear by its lens.
- Four renderers, picked by themselves: the shader on the live screen with Impeller, the same shader on a `GlassScene` for the web and Skia, a backdrop blur, and a solid surface.
- `GlassOpticalSpec` with the presets `resWebDefault`, `iosRegular`, `iosClear`, `frosted` and `droplet`.
- `GlassLayerGroup` and `GlassLight` for shared and moving light.
- Widgets: button, tab bar, navigation bar, segmented control, switch, slider, sheet, popover, context menu, sidebar and split view.
- `AppleTheme` design tokens, `SuperellipseBorder` and `GlassSpring`.
