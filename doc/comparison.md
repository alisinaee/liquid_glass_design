# How it compares

This package next to the other Liquid Glass packages for Flutter, and next to SwiftUI.

Checked on 2 January 2027. What is said about the other packages comes from their README files and pub.dev pages of that day; they were not run or measured for this. **n/s** means that the README does not say. Packages change quickly: if something is wrong or out of date, please [open an issue](https://github.com/alisinaee/liquid_glass_design/issues).

## Which one to take

- **Only iOS and macOS, and it has to be Apple's own glass:** SwiftUI, or a package that puts native views into Flutter, such as [cupertino_native](https://pub.dev/packages/cupertino_native), [cupertino_native_better](https://pub.dev/packages/cupertino_native_better) or [adaptive_platform_ui](https://pub.dev/packages/adaptive_platform_ui).
- **The largest set of widgets, tuned against captures of iOS and measured on an iPhone:** [liquid_glass_widgets](https://pub.dev/packages/liquid_glass_widgets).
- **Only the material, to build your own widgets:** [liquid_glass_renderer](https://pub.dev/packages/liquid_glass_renderer), if a prerelease with Flutter GPU is fine, or [liquid_glass_easy](https://pub.dev/packages/liquid_glass_easy).
- **This package:** refraction on the web and with Impeller from one shader, names and behaviour close to SwiftUI (`glassEffect`, ids, unions, transitions, concentric corners), every value of the glass open to change, and a live catalog to try it all.

## Packages that draw the glass in Flutter

| | liquid_glass_design | liquid_glass_widgets | liquid_glass_renderer | liquid_glass_easy |
|---|---|---|---|---|
| Version | 0.2.0 | 1.37.0 | 1.0.0-dev.3 | 5.2.0 |
| Downloads in 30 days | new | 228,594 | 38,421 | 37,528 |
| Licence | MIT | MIT | Apache 2.0 | MIT |
| Needs Flutter | 3.41 | 3.41 | 3.47, with Flutter GPU for full glass | 3.3 |
| Dependencies besides Flutter | none | none | 9 | `meta` |
| Platforms on pub.dev | all six | all six | Android, iOS, macOS, web | all six |
| **Material** | | | | |
| Refraction with Impeller | yes | yes | yes, with Flutter GPU | yes |
| On the web | the same shader, inside a `GlassScene` | a lighter shader | no refraction (`FakeGlass`) | refraction, inside a `LiquidGlassView` |
| Sees live widgets behind it on the web | no, only the background of the scene | n/s | yes, as a blur | no, only the captured background |
| Shapes that flow together | up to 12 | yes, limit n/s | up to 16 | up to 8 |
| Shapes cut out of glass | no | yes | n/s | n/s |
| Colour dispersion | yes | yes | yes | yes |
| Twist, ripple and zoom of the whole face | yes | n/s | magnifiers | magnification |
| Tint adapts to what lies behind | no | yes | n/s | yes |
| Works inside an `Opacity` | no, use `presence` | yes | above a whole layer | n/s |
| Neon and lamps that colour the rim (`NeonText`, `GlassGlow`) | yes | a `GlassGlow` effect; what lights it is not documented | a touch glow (`GlassGlow`) | n/s |
| **Motion** | | | | |
| Grows out of and melts into its neighbour by id, as `glassEffectID` | yes | morphs from a trigger | n/s | morphs between contents |
| Stretches when pulled | yes | yes | yes | yes |
| Light that moves | yes, `GlassLight` | n/s | n/s | n/s |
| 3D tilt towards the pointer, with depth (`GlassTilt`, `GlassDepth`) | yes | n/s | n/s | n/s |
| **Kit** | | | | |
| Widgets | over 40 | over 65 | the material only | about 12 |
| Navigation bar, tab bar, toolbar | yes | yes | no | app bar and tab bar |
| Navigation bar that stays during a push | no | yes | no | n/s |
| Menus with submenus | yes | yes | no | n/s |
| Sheets with heights | yes | yes | no | yes, with Flutter's own |
| Date picker | yes | yes | no | n/s |
| Colour picker | grid, spectrum and sliders | swatches and palettes | no | n/s |
| Gauge | yes | n/s | no | n/s |
| Side inspector | yes | n/s | no | n/s |
| Text magnifier and edit menu | no | yes | no | n/s |
| Tips, as in TipKit | no | yes | no | n/s |
| **Proof** | | | | |
| Tuned against captures of iOS | no | yes | yes | n/s |
| Published speed measurements | not on a phone yet | yes, iPhone 16 Pro | yes, in its audit | n/s |
| Live catalog on the web | yes | n/s | n/s | n/s |
| Reduced motion, high contrast, keyboard, right to left | yes | yes | n/s | n/s |

### What the words mean

Drawn with this package. More on each in the [design guide](design-guide.md).

| In the tables | |
|---|---|
| **Refraction**, next to a plain blur | <img src="../screenshots/kit/guide/24-blur-and-refraction.webp" width="420" alt="The same stripes twice: a plain blur leaves them straight, Liquid Glass bends them at its edge"> |
| **Shapes that flow together** | <img src="../screenshots/kit/guide/07-merge.webp" width="420" alt="Two round pieces of glass come close, join into one shape and part again"> |
| **Grows out of its neighbour by id** | <img src="../screenshots/kit/guide/06-menu.webp" width="420" alt="A round glass button flows open into a menu and back"> |
| **Stretches when pulled** | <img src="../screenshots/kit/guide/25-stretch.webp" width="420" alt="A finger pulls a glass capsule, which stretches, and swings back when let go"> |
| **3D tilt** | <img src="../screenshots/kit/guide/22-tilt.webp" width="420" alt="A flat card beside the same card turned towards the pointer, its title floating above it"> |
| **Neon** that colours the rim | <img src="../screenshots/kit/guide/27-neon-light.webp" width="420" alt="A pink neon sign and a cyan neon note colour the rims of the glass beside them"> |

## Packages that show Apple's own views

[cupertino_native](https://pub.dev/packages/cupertino_native) (0.1.1), [cupertino_native_better](https://pub.dev/packages/cupertino_native_better) (2.27.0) and [adaptive_platform_ui](https://pub.dev/packages/adaptive_platform_ui) (1.1.0) take another way: they place UIKit or AppKit controls into the Flutter app.

| | This package | Native views |
|---|---|---|
| Looks like iOS | inspired by it | is the real thing, on iOS 26 and newer |
| Other platforms | the same glass everywhere | iOS and macOS, or iOS and Android; `adaptive_platform_ui` shows Material on Android |
| Older iOS | the same glass | the older design |
| Changes to the material | every value | what Apple allows |
| Glass on your own shapes and widgets | yes | mostly the controls they ship |
| How it is put together | Flutter widgets in one scene | platform views, with their cost and limits when clipped, animated or scrolled |
| Follows future changes by Apple | with a new version of the package | with the system |
| 3D tilt and neon light | yes, ready-made | no ready-made one; `rotation3DEffect` turns a view, the rest is your own code |

## SwiftUI

The names on the left are SwiftUI's, of iOS 26.

![A screen drawn with this package, each part named twice: navigation bar, menu, search, glass effect, toggle, prominent button, bottom accessory and tab bar, with the SwiftUI name and the name here](../screenshots/kit/guide/26-swiftui-names.webp)

| SwiftUI | This package | |
|---|---|---|
| **Glass** | | |
| `.glassEffect(_:in:)` | `.glassEffect()`, `GlassEffect`, `GlassSurface` | yes |
| `Glass.regular`, `.clear`, `.identity` | `Glass.regular`, `.clear`, `.identity` | yes |
| `.tint(_:)`, `.interactive()` | the same | yes |
| `GlassEffectContainer` | `GlassMerge`; `GlassLayerGroup` shares the backdrop only | up to 12 shapes |
| `glassEffectID`, `glassEffectUnion`, `glassEffectTransition` | `glassId`, `glassUnion`, `glassTransition` | yes |
| `ConcentricRectangle`, `containerShape` | `GlassConcentricRectangle`, `GlassContainerShape` | the inset is given, not measured |
| `backgroundExtensionEffect` | `GlassBackgroundExtension` | the child must not use a `GlobalKey` |
| `scrollEdgeEffectStyle` | `GlassScrollEdge`, soft and hard | yes |
| Adapts to light and dark content behind it | | no: it follows the theme |
| **Bars and navigation** | | |
| `TabView`, `tabBarMinimizeBehavior`, `tabViewBottomAccessory` | `GlassTabBar` | yes |
| `Tab(role: .search)`, `.badge` | `GlassTabSearch`, `GlassTabItem.badge` | yes |
| `ToolbarItemGroup`, `ToolbarSpacer`, `sharedBackgroundVisibility` | `GlassToolbar`, `GlassToolbarSpacer`, `sharedBackground` | yes |
| `NavigationStack` | `GlassNavigationBar`, `SliverGlassNavigationBar` | bars only: no morph between pages |
| `NavigationSplitView`, `.inspector` | `GlassSplitView`, `GlassSidebar`, `GlassInspector` | yes |
| `.searchable` | `GlassSearchBar` | no suggestions or scopes |
| **Controls** | | |
| `.buttonStyle(.glass)`, `.glassProminent` | `GlassButton` | yes |
| `controlSize`, `buttonBorderShape`, `ButtonRole` | `controlSize`, `shape`, `role` | yes |
| `Toggle`, `Stepper` | `GlassSwitch`, `GlassChip`, `GlassStepper` | yes |
| `Slider` with ticks and a neutral value | `GlassSlider` | yes |
| `Picker` | `GlassPicker` (menu, wheel), `GlassSegmentedControl` | the options are texts |
| `DatePicker` | `GlassDatePicker` | wheels for the time only |
| `ColorPicker` | `GlassColorPicker` | no eyedropper |
| `TextField`, `SecureField`, `TextEditor` | `GlassTextField`, `GlassSecureField`, `GlassTextEditor` | yes |
| **Menus and presentation** | | |
| `Menu`, `.contextMenu` | `GlassMenuButton`, `GlassContextMenu` | yes, without a preview |
| `.sheet`, `presentationDetents` | `showGlassSheet` | heights below a width of 720 only |
| `.alert`, `.confirmationDialog`, `.popover` | `showGlassAlert`, `showGlassActionSheet`, `showGlassPopover` | yes |
| **Content and status** | | |
| `List`, `Form`, `GroupBox`, `.swipeActions` | `GlassListSection`, `GlassCard`, `GlassSwipeActions` | yes |
| `DisclosureGroup`, `ContentUnavailableView` | `GlassDisclosureGroup`, `GlassContentUnavailable` | yes |
| `Gauge`, `ProgressView` | `GlassGauge`, `GlassProgress` | yes |
| **Also here** | | |
| | `GlassTilt`, `GlassDepth` | 3D tilt and floating layers |
| | `NeonText`, `NeonIcon`, `NeonPath`, `GlassGlow`, `GlassGlowScope` | neon that lights the glass |
| **Not here** | | |
| `TipKit`, `ShareLink`, `PhotosPicker`, `Map`, `Chart`, `Table`, widgets, Live Activities | | no |
