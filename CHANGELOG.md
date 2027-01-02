# Changelog

## Unreleased

- Glass that turns in 3D: `GlassTilt` on `GlassSurface`, `GlassCard`, `GlassButton` and `GlassEffect` makes it follow the pointer with real perspective, and `GlassDepth` lets content float above it. Off unless asked for.
- Neon that lights the glass: `NeonText`, `NeonIcon`, `NeonPath` and `GlassGlow` in a `GlassGlowScope` colour the rim and face of glass near them.
- A design guide in `doc/design-guide.md`.
- README: how fast the glass is on the web, with and without `--wasm`.
- Merged glass: its shadow has the exact outline of the glass, so it no longer looks like a second layer around drops, necks and holes, and its rim runs evenly all round.
- `showGlassAlert`, `showGlassActionSheet`, `showGlassPopover`, `showGlassSheet` and `showGlassToast` take `useRootNavigator` (default `true`), so that a nested navigator can keep them inside its `GlassScene`.
- `GlassTextField` and `GlassSearchBar` write typed text in the font family around them, as the placeholder already did.
- `GlassSearchBar` lets Escape through when there is nothing to clear.
- Example: Glass Calendar, a full calendar with a Mac and an iPhone layout; run it with `flutter run -t lib/calendar.dart` in `example/`.
- SwiftUI's names for the glass: `Glass`, `GlassEffect` and `.glassEffect()`, with concentric corners by `GlassContainerShape` and `GlassConcentricRectangle`.
- New: `GlassPicker`, `GlassDatePicker`, `GlassColorPicker`, `GlassDisclosureGroup`, `GlassGauge`, `GlassTextEditor`, `GlassSecureField`, `GlassContentUnavailable`, `GlassInspector`, `GlassSwipeActions` and `GlassBackgroundExtension`.
- `GlassButton` has sizes, shapes and a destructive role. `GlassSlider` has ticks, end labels and a neutral value, and can go without its thumb.
- `GlassTabBar` has badges and a search tab that opens in place. Toolbar items have badges, a tint and can leave the shared background.
- Menus have sections, submenus, checkmarks, subtitles and disabled items. `showGlassSheet` takes `detents`. `GlassScrollEdge` has a hard style.
- Example: Liquid, where drops become a home screen, a player and controls; 18 looks to choose from, in the example apps too; a new playground and catalog.
- Example: the catalog shows all components and the new options, with pages for GlassTilt and neon, with the 18 looks to try on each.
- A comparison with similar packages and SwiftUI in `doc/comparison.md`.

## 0.1.0

First release.

**Material**

- `GlassSurface`: refraction and colour dispersion on a rounded rim, a soft middle, light on the rim, a colour tint and shadows. It can be pressed, pulled and moved.
- `GlassMerge`: pieces that come close flow into one shape, and grow out of or melt into each other, up to 12 in one pass.
- `GlassLayerGroup`: its glass shares copies of the screen and one blur, which makes many pieces fast. `shareBackdrop` turns that off.
- Four renderers, picked by themselves: the shader on the live screen with Impeller, the same shader on a `GlassScene` for the web and Skia, a backdrop blur, and a solid surface for high contrast.
- `GlassScene` takes pictures of only the parts its glass looks at, which keeps scrolling under a bar cheap on the web and with Skia.
- `GlassPressable` and `GlassPlate`: a button and a pane that stay plain where they lie on other glass.
- `GlassOpticalSpec` with the presets `resWebDefault`, `iosRegular`, `iosClear`, `frosted` and `droplet`, and `GlassLight` for a light that moves.

**Components**

- Bars: navigation bar, large title bar, tab bar that can shrink, follow a scroll position (`minimizeProgress`) and carry an accessory, toolbar, button group, sidebar, split view, scroll edge.
- Controls: button, switch, slider, segmented control, stepper, page control, progress, badge, chip.
- Overlays: sheet, popover, alert, action sheet, toast, menu button, context menu. `showGlassSheet` takes a `barrierColor`.
- Input and content: search bar, text field, card, list.

**Look and access**

- `AppleTheme` design tokens in light and dark, `SuperellipseBorder` and `GlassSpring`.
- Keyboard, screen readers, right to left, large text, high contrast, and no movement when animations are turned off.

**Examples**

- A live catalog with every component, a playground for every value of the glass, four example apps and a portfolio site.
