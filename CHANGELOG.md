# Changelog

## Unreleased

- `GlassSlider` works with a keyboard and screen readers, shows a focus ring, takes a `focusNode` and runs from right to left in right-to-left layouts.
- With animations turned off, `showGlassSheet` no longer slides or fades.
- Sheets, alerts, action sheets, menus and toasts appear by their glass and fade only their content, so the glass keeps its background while it comes and goes.
- The README is a catalog of the kit, with a table of SwiftUI names; the package description and screenshots show the kit.
- The regular glass of `AppleThemeData.light()` and `dark()` is clearer: less blur, more bending and dispersion at the rim, a brighter edge. Secondary and accent text colours changed to stay readable on it.
- The knob of `GlassSwitch` and `GlassSlider` turns to glass while touched.
- `GlassScrollEdge` takes a `color`: it then fades without a layer of its own, so glass inside it still sees what is behind.
- Filled and tinted buttons use colours that keep text at 4.5:1.
- The gallery has a sharper background, bigger pictures, real bold fonts, and serves Flutter's engine itself.

- The shader files are now `liquid_glass_design_surface.frag` and `liquid_glass_design_shadow.frag`, so they cannot clash with shaders of other packages.
- Much faster glass with Impeller: the glass of a `GlassLayerGroup` shares copies of the screen and one blur.
- `GlassLayerGroup.shareBackdrop` turns that off, for content painted between two pieces of glass.
- Glass that is faded, filtered or masked from outside shows a plain blur, instead of a shifted dark shape.
- The glass of a group no longer leaves shadows behind when it is hidden or scrolled out, and a clip or fade takes its shadow with it.
- Cheaper shadows with Impeller: they are drawn once and stretched.
- `GlassToolbar`, `GlassButtonGroup`, `GlassSearchBar` and `GlassScrollEdge`.
- `GlassTabBar` can be `minimized` and takes an `accessory`. Fixed its active pill in right-to-left layouts and its labels overflowing at large text.
- `GlassMenuButton`, `showGlassAlert`, `showGlassActionSheet` and `showGlassToast`.
- `GlassContextMenu` rows can be used by keyboard and are at least 44 px high.
- `GlassStepper`, `GlassPageControl`, `GlassProgress`, `GlassBadge` and `GlassChip`.
- `GlassTextField`, `GlassCard`, `GlassListSection` and `GlassListTile`.
- `GlassAlert`, `GlassToast` and `GlassSheet`: the panels of the overlays, to place in a layout of your own.
- Fixed underlined text in alerts, action sheets, menus, sheets and toasts in apps without a `Material` above them.
- Icon buttons are at least 44 px, a button is one node to screen readers, a chip's remove button stands closer to its label and a badge dot sits on the corner.
- The demo is now a gallery of every component with code to copy; the portfolio is one of its live examples, at `portfolio/`.

## 0.1.0

First release.

- `GlassSurface`: refraction on a rounded rim, a soft middle, colour dispersion, light on the rim, tint, two shadows and continuous corners. It can be pulled, react to the pointer, float and appear by its lens.
- Four renderers, picked by themselves: the shader on the live screen with Impeller, the same shader on a `GlassScene` for the web and Skia, a backdrop blur, and a solid surface.
- `GlassOpticalSpec` with the presets `resWebDefault`, `iosRegular`, `iosClear`, `frosted` and `droplet`.
- `GlassLayerGroup` and `GlassLight` for shared and moving light.
- Widgets: button, tab bar, navigation bar, segmented control, switch, slider, sheet, popover, context menu, sidebar and split view.
- `AppleTheme` design tokens, `SuperellipseBorder` and `GlassSpring`.
