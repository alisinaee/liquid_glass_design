# How it works

## Two ways to see behind the glass

- **Impeller.** The glass is a backdrop filter that runs a fragment shader on the live screen.
- **Web and Skia.** A filter cannot run a shader there. `GlassScene` takes a blurred picture of its `background`, and the same shader reads that picture. This is why other widgets are not seen.

Both use `shaders/liquid_glass.frag`. The glass works out its place on the screen in every painted frame, so it stays right while it is scrolled, scaled or turned. Transforms with perspective are not followed.

Without either, you get a backdrop blur with a tint and a painted rim. With high contrast or low power mode you get a solid surface.

## The lens

The shader does this for every pixel of the glass:

1. It finds the distance to the outline, a box with continuous corners, and the direction outwards.
2. The whole face can magnify, bulge, turn and ripple, as the look says.
3. Near the edge the rim bends light much harder, so it shows a squeezed strip of what lies further inside.
4. It blurs with a few samples on a disc: soft in the middle, clearer on the rim, and more where the rim squeezes much into one pixel, so it does not flicker. The same samples split the colours.
5. It adds the tint, which gets thinner towards the edge.
6. It lights the side that faces the light, and a little of the far side. The pointer adds a glow.

The picture is blurred a little before the samples. More than about twice that blur would show the samples, so the rim is never clearer than about half of the middle.

The values of a look are made for a shorter side of 420 logical pixels. Smaller glass is thinner: rim, bend and shadow scale down.

## Shadows

`shaders/glass_shadow.frag` draws a wide soft shadow and a tight one where the glass touches. Nothing is drawn under the glass itself. A `GlassLayerGroup` draws all its shadows before its first glass, so they never fall on a neighbour.

## Movement

Pulling, hovering and light use springs. `GlassLight` is read in every frame, so light moves without rebuilding widgets.

## Tests

`flutter test` runs on a renderer without Impeller. The engine tests load the shader for a `GlassScene` and read pixels. Nothing here is tested on real phones yet.
