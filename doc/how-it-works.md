# How it works

## Two ways to see behind the glass

- **Impeller.** The glass is a backdrop filter that runs a fragment shader on the live screen.
- **Web and Skia.** A filter cannot run a shader there. `GlassScene` takes a blurred picture of its `background`, and the same shader reads that picture. This is why other widgets are not seen.

Both use `shaders/liquid_glass_design_surface.frag`. The glass works out its place on the screen in every painted frame, so it stays right while it is scrolled, scaled or turned. Transforms with perspective are not followed.

Without either, you get a backdrop blur with a tint and a painted rim. With high contrast or low power mode you get a solid surface.

## Many pieces of glass

A copy of the screen and a blur for every piece is what costs. With Impeller, the glass of a `GlassLayerGroup` shares them. Pieces that are painted one after the other without lying on each other form a run. The first of them draws the blur under all of the run, which the engine works out once, and their shaders then read one copy that has it. Near the outline the shader keeps its samples inside the glass, where the picture is blurred.

A piece that is faded, filtered or masked from outside is not drawn straight onto the screen, so the shader cannot tell where it is: it gets a plain blur until that ends. A piece that lies on glass of the run starts the next one, so it shows what is under it. Glass outside a group takes its own copy. The runs go by the paint order of the last frame. Content painted between two pieces of a run, such as a card under the later one only, is not in their copy: set `shareBackdrop: false` on the group then.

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

`shaders/liquid_glass_design_shadow.frag` draws a wide soft shadow and a tight one where the glass touches. Nothing is drawn under the glass itself. A `GlassLayerGroup` draws all its shadows before its first glass, so they never fall on a neighbour. With Impeller a shadow is drawn once into a small picture that is then stretched to each piece, because running its shader for every piece in every frame costs much more.

## Merged glass

The pieces below a `GlassMerge` draw no glass of their own. It collects their boxes while the frame is composed and draws them all with `shaders/liquid_glass_design_merged.frag`: the outlines are joined by a smooth minimum. How far two of them reach for each other goes by whether they face each other, so a gap gets a neck and edges that run alongside get no belly. Two pieces join when the gap is below `spacing`. The slope of the joined field shrinks where two sides pull against each other, so the lens has no seam there. The single glass and its shader are not touched by this.

`GlassMergeModel` holds a spring for the box of every piece. A piece that goes stays as a shape until it has melted away. The content of each piece is moved with its box by a layer of its own, without painting it again. At rest no frame is asked for.

The values are uploaded in `lib/src/engine/glass_merge.dart` and `GlassLens.mergedUniforms`. Change them together with the shaders.

## Movement

Pulling, hovering and light use springs. `GlassLight` is read in every frame, so light moves without rebuilding widgets.

## Tests

`flutter test` runs on a renderer without Impeller. The engine tests load the shader for a `GlassScene` and read pixels. Nothing here is tested on real phones yet.
