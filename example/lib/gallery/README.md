# The gallery

The catalog of the kit. It is built with the kit itself: a test fails on a Material
control that the kit offers.

## A component

1. Add its plain data to `catalog/info.dart`: name, slug, category, summary, code,
   Apple counterpart, and, once it has controls, properties and do / don't. This file
   imports nothing, so that a script can read it.
2. Add its demo to the list of its category in `demos/`.

That gives it a page, a tile, a search result and a `#/shot/<slug>` picture.

3. Write its address into its section in `catalog/sections.dart`.
4. Take its README picture: the `#/shot/<slug>?theme=dark` page at 800 × 500 with a
   pixel ratio of 2, saved as `screenshots/kit/<slug>.webp` below 60 KB. Then write the
   README again with `dart tool/readme.dart`.

A component whose demo is its playground at some values goes into `demos/newer.dart`.

## The views of a component

Examples, Playground, Code and Guidelines. The panel of the Playground has a Look group,
the presets and the properties. A look is one of the 18 of the studio, tried on the stage:
`catalog/look.dart` puts its glass into the theme, keeps text as readable as before and
adds it to the code. It is in the address as `?look=<id>`. It changes the material; the
colour of the dyed looks belongs to a surface and does not reach the components.
Presets that are named as the options of one choice are not shown: that row says it.

## Sections

Foundations, Layout and organisation, Menus and actions, Navigation and search,
Presentation, Selection and input, and Status, in the order of `catalog/sections.dart`.
The Components page shows each component's first presets on a ground of soft shapes
(`catalog/specimen.dart`).

## Controls for a component

Write a `ComponentSpec` in `playgrounds/` and list it in `componentSpecs` of
`catalog/registry.dart`:

- `controls`: one `Control` each (choice, number, count, flag, colour), with default and range.
- `build`: the component from the `Values`.
- `code`: the Dart that builds the same, with `dartCall`.
- `variants`: named sets of values, shown as Presets; three to five.
- `size` and `wallpaper` of its stage.

Copy `playgrounds/button.dart`.

## An example app

Write it in `apps/` and add it to `exampleApps` in `pages/examples.dart`, with its
`build`, the ground of its card (`preview`), the components it `uses` and a `code`
excerpt. `apps/frame.dart` gives it the device frame, or the whole screen of a phone.
Its address is `#/examples/<slug>`.

## A stage

`Stage` shows a child on one of the moving backgrounds, with the glass scene set up.
Give it the `size` the child is drawn at; it is scaled to fill the stage. Never put
glass on glass, and no text straight on a background.

A new background is a shader in `shaders/` (uniforms as in `common.glsl`), listed in
`pubspec.yaml` and in `wallpapers` of `backgrounds/backgrounds.dart`.
