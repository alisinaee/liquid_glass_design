# How it works

## Two ways to see behind the glass

- **Impeller.** The glass is a backdrop filter that runs a fragment shader on the live screen.
- **Web and Skia.** A filter cannot run a shader there. `GlassScene` takes a blurred picture of its `background`, and the same shader reads that picture. This is why other widgets are not seen.

Both use `shaders/liquid_glass_design_surface.frag`. The glass works out its place on the screen in every painted frame, so it stays right while it is scrolled, scaled or turned. A transform with perspective around it is followed too, by the shader of turned glass (see below).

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

## Glass turned in space

`GlassSurface.tilt` turns a piece of glass towards the pointer or finger. `GlassPose` makes a 4 by 4 matrix with perspective from the springs of `GlassBody`, about the middle of the glass. The content, hit tests, semantics, clip, focus ring, plain blur and solid surface all go through that matrix.

The lens needs no matrix of its own: it works on the flat glass. `shaders/liquid_glass_design_tilt.frag` is the same lens (`..._lens.glsl`) with two homographies, one from a fragment to the flat glass and one from there to the picture. So the flat face shows exactly what lies behind it, and the rim bends in the turned glass. With Impeller a fragment is a pixel of the screen. With a `GlassScene` the canvas itself is turned, so a fragment already lies on the glass. The values are uploaded in `GlassLens.tiltUniforms`. The shader also widens and brightens the rim on the side that came nearer, bends more there, and moves a soft reflection across the face. The light direction turns as if the lamp stood still.

The shadow is drawn through the same matrix, so its cut-out is the outline of the glass. It drops further, gets softer, slides away from the near side (`uSlide`), and its contact part fades. Turned glass runs the shadow shader and does not use the stretched picture.

At rest there is no pose, and the glass is drawn exactly as without a tilt. With reduced motion it stays flat and only the light moves. With high contrast the solid surface turns without glare. Inside a `GlassMerge` glass stays flat. The lifted glass keeps its place in the paint order, and hover uses its box at rest, so it does not flicker at the edges.

`GlassDepth` lets content float above the face. Seen from the eye, a point at height `z` lies where a scaled and moved copy of the face would put it, so it is only a transform on the face: a layer is moved and nothing is painted again. While the glass is turned, the outline that cuts the content leaves out what floats above the face, which paints that content again.

## Neon and lamp light

`NeonText`, `NeonIcon`, `NeonPath` and `GlassGlow` put themselves on the list of the `GlassGlowScope` around them. Nothing tells the glass: while a frame is composed, every piece asks where the lights are right then, from the render tree. So a light that scrolls or moves takes its colour along the rim in the same frame, without a rebuild, and at rest nothing asks for frames. A light that a list has scrolled away is gone, one that is half cut or faded counts less. One that is removed from the tree leaves its last place and colour behind, which die down in 200 ms.

Lights ignore what lies between them and the glass. There are no shadows and no paint order: a light behind a wall, a card or a covering sheet still lights the glass, as long as it is painted and the clips around it leave it in view. A scope around one part of the screen keeps its lights there.

The light is a pass of its own, drawn over the glass and under its content: `shaders/liquid_glass_design_glow.frag`, and `..._merged_glow.frag` for merged glass. Both light with `..._glow.glsl`. It reads no picture, so it is the same on Impeller and on a `GlassScene`, and the lens shaders and their values are as they were. Glass with no light near adds no layer and costs nothing; lit glass costs one more draw over its box. It has the outline of the glass exactly. Turned glass draws it through its perspective, with the lights mapped back onto the flat glass.

Per pixel, each lamp is a box. The rim that faces it is lit, by a falloff that ends smoothly at its reach; a lamp under or on the glass shines into the bevel from inside. Colours are added and rolled off, never clipped. Glass takes the six strongest; the seventh and the sixth cross over at no brightness, so none pops. The values are uploaded in `lib/src/engine/glass_glow.dart`.

The blur-only fallback draws a plain coloured edge. The solid surface of high contrast and low power has no coloured light.

A neon tube itself is drawn into two pictures, unlit and alight, when its look or size changes. A frame of warming up only shows them more or less strongly. Letters of variable fonts are made of overlapping parts, so a tube is only ever a line under the fill of its glyph, or one with the fill taken away again: it follows the outline of the joined letter.

Refraction is another matter: with Impeller the glass sees neon behind it anyway. With a `GlassScene` it sees the `background` only, so put neon that should be bent there; neon in `child` lights the glass all the same. The scope belongs around the scene.

## Movement

Pulling, hovering and light use springs. `GlassLight` is read in every frame, so light moves without rebuilding widgets.

## Tests

`flutter test` runs on a renderer without Impeller. The engine tests load the shader for a `GlassScene` and read pixels. Nothing here is tested on real phones yet.
