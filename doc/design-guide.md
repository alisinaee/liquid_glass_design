# Design guide

How to build a good interface with Liquid Glass: what a piece of glass is made of, how it behaves, and the rules that keep it clear and calm. The rules follow the ideas of Apple's Human Interface Guidelines in our own words; the pictures are all drawn with this package.

Each rule names the part of the kit that helps with it.

## Structure

### The layers of a piece of glass
<!-- picture 1: anatomy, exploded -->

From back to front:

1. **Content** lies behind the glass. Without detail or colour there, glass has nothing to bend.
2. **Shadow** lifts the glass off the content. It starts exactly at the outline.
3. **Lens** bends, blurs and tints the picture behind. The middle is soft, the edge bends hard.
4. **Rim** catches the light, brightest on the side that faces it.
5. **Label** lies on top: text and icons, always sharp.

### The layers of a screen
<!-- picture 2: content layer and floating layer -->

Keep two layers apart. **Content** is flat and calm: lists, pictures, text. **Controls** float above it in glass: bars, buttons, menus, sheets. Glass says "this floats and can be used", so glass on content weakens both.

### Corners that fit
<!-- picture 3: concentric corners, right and wrong -->

A shape inside another has the same centre for its corners: inner radius = outer radius − gap. Equal radii look pinched. `GlassContainerShape` and `GlassConcentricRectangle` work it out.

### Groups
<!-- picture 4: toolbar grouping -->

What belongs together shares one piece of glass; what does not gets a gap. Keep a main action on its own. `GlassToolbarGroup`, `GlassToolbarSpacer`, `GlassButtonGroup`.

## Behaviour

### Touch answers at once
<!-- motion 5: press, hover and tilt -->

Glass gives way under the finger, lights up where it is touched, and springs back. The answer starts in the same frame as the touch; the spring may take its time.

### Shapes flow, they do not jump
<!-- motion 6: a button opens into a menu -->

A menu grows out of its button and returns to it, so people know where it came from. Use `GlassMerge` with the same `glassId` on both.

### Near things join
<!-- motion 7: two pieces merge and part -->

Two pieces that come close become one. Use it to show that things belong together, not as decoration. `GlassMerge.spacing` sets how near.

### Bars make room
<!-- motion 8: tab bar shrinks on scroll -->

While people read, bars shrink; they return on the way back up. `GlassTabBar.minimizeProgress`.

### Content fades under a bar
<!-- picture 9: scroll edge soft and hard -->

Text that scrolls below a bar must not fight with its labels. Use a soft `GlassScrollEdge` below a few floating controls and a hard one below dense bars.

### Springs, not curves
<!-- motion 10: spring beside a fixed curve -->

A spring keeps its speed when it is interrupted, so a movement can be caught and turned at any time. Small controls: quick, with hardly any bounce. Large surfaces: slower, with none. `GlassSpring`.

## Right and wrong
<!-- pictures 11 to 18: pairs, one for each row -->

| | Do | Don't |
|---|---|---|
| **Where** | Glass for controls and navigation | Glass for every card of a list |
| **Stacking** | One layer of glass, with plain shapes on it (`GlassPlate`) | Glass on glass |
| **Amount** | A few pieces at once | A screen full of glass |
| **Behind it** | Pictures, colour, detail | A plain grey page |
| **Text** | `iosRegular` or `frosted` below text, 4.5:1 or better | Thin text on clear glass over a photo |
| **Colour** | Tint the one main action | A different tint for each button |
| **Size** | At least 44 × 44 to touch, also for small icons | Small targets close together |
| **Appearing** | `presence`, so that the lens forms | `Opacity`, which hides what lies behind from the glass |

## Which look for what
<!-- picture 19: the looks over the same scene -->

| Look | Good for | Careful with |
|---|---|---|
| `iosRegular` | Most bars, buttons and menus | |
| `iosClear` | A few large controls over rich pictures | Small text |
| `frosted` | Sheets, long text, forms | Showing off: little is seen through it |
| `droplet` | Loupes, single round buttons | Text |

## For everybody
<!-- picture 20: the same screen with high contrast, large text, right to left -->

- **High contrast:** glass becomes a solid surface with a clear border.
- **Reduced motion:** nothing stretches, floats or turns; changes are direct.
- **Less transparency:** Flutter has no flag for it. Offer a setting, and pass `GlassTierPolicy(lowPowerMode: true)`.
- **Keyboard:** every control can be reached and shows where it is.
- **Never by colour or light alone:** add a word, an icon or a shape.

## Fast
<!-- picture 21: one copy for many pieces -->

- Put neighbours into one `GlassLayerGroup`: they share one copy of the screen.
- Large blurred areas cost most. Prefer a slim bar to a full panel.
- Let glass rest: at rest no frames are drawn.
- Try it on the slowest phone you support.

## Before you ship

- [ ] Every label is readable over the brightest and the darkest content.
- [ ] No glass lies on glass.
- [ ] One main action has colour, the rest have none.
- [ ] Everything to touch is at least 44 × 44.
- [ ] It works with high contrast, reduced motion, large text, right to left and a keyboard.
- [ ] Menus and sheets come from where they were opened.
- [ ] It stays smooth while scrolling on a real phone.

See also [How it works](how-it-works.md) and [How it compares](comparison.md).
