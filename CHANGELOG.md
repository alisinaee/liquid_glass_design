# Changelog

## Unreleased

- Portfolio demo: the back button keeps its label while it slides away, a plain link has a globe,
  and the loading page says who it is about.
- Example catalog: the playground draws its code once a drag rests, not during it.
- The README is rebuilt from the example catalog, with new pictures.
- On the web and with Skia, `GlassScene` takes pictures of only the parts its glass looks at, which makes
  scrolling under a bar much cheaper.
- Example catalog: every component has a live stage with controls, and its code is compiled by a test.
- Example catalog: Music player, Control centre, Maps and Photos apps under Examples.
- The catalog’s playground is a studio for every value of the glass, with code and shareable links.
- `GlassPressable` and `GlassPlate` are public: a button and a pane that stay plain where they lie on other glass.
- `GlassSegmentedControl` on other glass is drawn as a plain plate.
- `showGlassSheet` takes a `barrierColor`.
- `GlassTabBar.minimizeProgress` lets the bar follow a scroll position.
- Example portfolio: boxes leave, the Simple page and new entries arrive as on the site; finger slide over the menu, thin scrollbar, device tilt, and one drawing thread.
- Example portfolio: hover, pull, menu, lists, filters, the Simple page and links behave as on the real site; choosing an entry, a filter or a tab now shows it.

## 0.1.0

First release.

**Material**

- `GlassSurface`: refraction and colour dispersion on a rounded rim, a soft middle, light on the rim, a colour tint and shadows. It can be pressed, pulled and moved.
- `GlassMerge`: pieces that come close flow into one shape, and grow out of or melt into each other, up to 12 in one pass.
- `GlassLayerGroup`: its glass shares copies of the screen and one blur, which makes many pieces fast. `shareBackdrop` turns that off.
- Four renderers, picked by themselves: the shader on the live screen with Impeller, the same shader on a `GlassScene` for the web and Skia, a backdrop blur, and a solid surface for high contrast.
- `GlassOpticalSpec` with the presets `resWebDefault`, `iosRegular`, `iosClear`, `frosted` and `droplet`, and `GlassLight` for a light that moves.

**Components**

- Bars: navigation bar, large title bar, tab bar that can shrink and carry an accessory, toolbar, button group, sidebar, split view, scroll edge.
- Controls: button, switch, slider, segmented control, stepper, page control, progress, badge, chip.
- Overlays: sheet, popover, alert, action sheet, toast, menu button, context menu.
- Input and content: search bar, text field, card, list.

**Look and access**

- `AppleTheme` design tokens in light and dark, `SuperellipseBorder` and `GlassSpring`.
- Keyboard, screen readers, right to left, large text, high contrast, and no movement when animations are turned off.
