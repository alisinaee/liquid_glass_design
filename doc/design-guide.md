# Design guide

How to build a good interface with Liquid Glass: what a piece of glass is made of, how it behaves, and the rules that keep it clear and calm. The rules follow the ideas of Apple's Human Interface Guidelines in our own words; the pictures are all drawn with this package, by [`example/tool/guide`](../example/tool/guide/make.dart).

Each rule names the part of the kit that helps with it.

## Structure

### The layers of a piece of glass
![Five flat layers pulled apart, from bottom to top: a landscape as content, the shadow of a rounded shape, the lens that blurs and bends the landscape inside that shape, the thin bright rim, and the label Start](../screenshots/kit/guide/01-anatomy.webp)

From back to front:

1. **Content** lies behind the glass. Without detail or colour there, glass has nothing to bend.
2. **Shadow** lifts the glass off the content. It starts exactly at the outline.
3. **Lens** bends, blurs and tints the picture behind. The middle is soft, the edge bends hard.
4. **Rim** catches the light, brightest on the side that faces it.
5. **Label** lies on top: text and icons, always sharp.

### The layers of a screen
![A screen pulled apart into two layers: below, a flat list of walks; above it, a title bar, a round add button and a tab bar in glass](../screenshots/kit/guide/02-screen-layers.webp)

Keep two layers apart. **Content** is flat and calm: lists, pictures, text. **Controls** float above it in glass: bars, buttons, menus, sheets. Glass says "this floats and can be used", so glass on content weakens both.

### Corners that fit
![Two corners side by side. Do: outer radius 132, gap 40, inner radius 92, both circles around one centre. Don’t: inner radius 132 too, two centres, and the corner looks pinched](../screenshots/kit/guide/03-concentric-corners.webp)

A shape inside another has the same centre for its corners: inner radius = outer radius − gap. Equal radii look pinched. `GlassContainerShape` and `GlassConcentricRectangle` work it out.

### Groups
![A toolbar over a photo: bold, italic and underline share one piece of glass, a gap parts them from picture and share, and a blue Done button stands on its own](../screenshots/kit/guide/04-groups.webp)

What belongs together shares one piece of glass; what does not gets a gap. Keep a main action on its own. `GlassToolbarGroup`, `GlassToolbarSpacer`, `GlassButtonGroup`.

## Behaviour

### Touch answers at once
![A pointer moves over a glass card, which turns towards it while its title floats above the face; then it presses a glass button, which gives way, lights up and springs back](../screenshots/kit/guide/05-touch.webp)

Glass gives way under the finger, lights up where it is touched, and springs back. The answer starts in the same frame as the touch; the spring may take its time.

### Shapes flow, they do not jump
![A finger taps a round glass button, which flows open into a menu with Save, Share and Keep offline; a tap on an item makes the menu flow back into the button](../screenshots/kit/guide/06-menu.webp)

A menu grows out of its button and returns to it, so people know where it came from. Use `GlassMerge` with the same `glassId` on both.

### Near things join
![A large and a small round piece of glass come together and part again. Below a gap of 40, the spacing, they join through a neck into one shape](../screenshots/kit/guide/07-merge.webp)

Two pieces that come close become one. Use it to show that things belong together, not as decoration. `GlassMerge.spacing` sets how near.

### Bars make room
![A list scrolls down and the tab bar below it shrinks to the current tab, with the mini player beside it; on the way back up the bar returns](../screenshots/kit/guide/08-bar-shrinks.webp)

While people read, bars shrink; they return on the way back up. `GlassTabBar.minimizeProgress`.

### Content fades under a bar
![Two scrolled lists. Soft edge: rows fade out gradually under two floating buttons. Hard edge: rows end at a line under a bar with a title and a segmented control](../screenshots/kit/guide/09-scroll-edge.webp)

Text that scrolls below a bar must not fight with its labels. Use a soft `GlassScrollEdge` below a few floating controls and a hard one below dense bars.

### Springs, not curves
![Two glass knobs get the same targets and are turned around mid-way. The spring keeps its speed and turns smoothly; the fixed curve stops dead and starts over, a sharp corner in its line of position over time](../screenshots/kit/guide/10-spring.webp)

A spring keeps its speed when it is interrupted, so a movement can be caught and turned at any time. Small controls: quick, with hardly any bounce. Large surfaces: slower, with none. `GlassSpring`.

## Right and wrong
| | Do | Don't |
|---|---|---|
| **Where** | Glass for controls and navigation | Glass for every card of a list |
| **Stacking** | One layer of glass, with plain shapes on it (`GlassPlate`) | Glass on glass |
| **Amount** | A few pieces at once | A screen full of glass |
| **Behind it** | Pictures, colour, detail | A plain grey page |
| **Text** | `iosRegular` or `frosted` below text, dimmed by a tint over bright pictures, 4.5:1 or better | Thin text on clear glass over a photo |
| **Colour** | Tint the one main action | A different tint for each button |
| **Size** | At least 44 × 44 to touch, also for small icons | Small targets close together |
| **Appearing** | `presence`, so that the lens forms | `Opacity`, which hides what lies behind from the glass |

![Do: a plain list with a glass tab bar and search button. Don’t: every row of the list is a glass card of its own](../screenshots/kit/guide/11-where.webp)

![Do: a glass panel with three plain rows. Don’t: the three rows are glass on the glass panel, with rims and shadows piled up](../screenshots/kit/guide/12-stacking.webp)

![Do: two round buttons and a mini player in glass over a landscape. Don’t: titles, chips, numbers and notes all in glass, hiding the landscape](../screenshots/kit/guide/13-amount.webp)

![Do: glass over a colourful landscape, which bends at its edges. Don’t: the same glass on a plain grey page, where it looks like grey boxes](../screenshots/kit/guide/14-behind-it.webp)

![Do: bold white text on dimmed regular glass is easy to read. Don’t: thin white text on clear glass disappears over the bright sky](../screenshots/kit/guide/15-text.webp)

![Do: only the button Start walking is blue. Don’t: Share, Save, Map and Start walking each have a tint of their own](../screenshots/kit/guide/16-colour.webp)

![Do: four round buttons of 44 by 44 with room between them. Don’t: four buttons of 26 by 26 close together, where one fingertip covers two](../screenshots/kit/guide/17-size.webp)

![Do: with presence at 0.35, 0.7 and 1 the lens forms step by step. Don’t: inside an Opacity below 1 the glass shows no blur of what lies behind, only a faint outline](../screenshots/kit/guide/18-appearing.webp)

## Which look for what
![The four looks over the same stripes and words: iosRegular and frosted are soft, iosClear lets the words be read and bends them at its edge, droplet is a round lens](../screenshots/kit/guide/19-looks.webp)

| Look | Good for | Careful with |
|---|---|---|
| `iosRegular` | Most bars, buttons and menus | |
| `iosClear` | A few large controls over rich pictures | Small text |
| `frosted` | Sheets, long text, forms | Showing off: little is seen through it |
| `droplet` | Loupes, single round buttons | Text |

## 3D tilt

`GlassSurface.tilt` turns a piece of glass towards the pointer or finger, and `GlassDepth` lifts content above its face.

![The same card twice: at rest it lies flat; with the pointer at its top right corner it is turned in space, and its title floats above the face](../screenshots/kit/guide/22-tilt.webp)

- **Use it** on one thing that is worth playing with: a hero card, a pass, the main button. `GlassTilt.card` for panels, `GlassTilt.button` for buttons, `GlassTilt.subtle` for large surfaces and bars.
- **Do not use it** on long text, forms, rows of a list or many neighbours at once: what moves is harder to read and to hit.
- **Keep it small.** The lifted glass grows a little, so leave it room, or paint it after its neighbours.
- **Reduced motion:** it stays flat and only the light moves. Nothing may depend on the turn.

## Neon

`NeonText`, `NeonIcon`, `NeonPath` and `GlassGlow` light the rim of the glass near them, inside a `GlassGlowScope`.

![Do: one pink neon sign above a glass card with plain white text. Don’t: tubes in every corner and the text on the card glowing cyan, hard to read](../screenshots/kit/guide/23-neon.webp)

- **Use it** for one accent: a sign, a live state, a moment of celebration. It looks best on a dark page.
- **Do not use it** for body text, small labels or many things at once: the glow eats contrast.
- **Text on lit glass:** check it with the lights on and off. A light also reaches glass through whatever lies between them.
- **Reduced motion:** the tubes do not stutter as they warm up. **High contrast** and low power draw solid surfaces without coloured light.
- **Never as the only sign:** a lit tube needs a word or an icon that says the same.

## For everybody
![One small screen four times: as usual in glass; with high contrast in solid dark surfaces; with large text, where the panel grows; and right to left, with the back arrow on the right](../screenshots/kit/guide/20-for-everybody.webp)

- **High contrast:** glass becomes a solid surface with a clear border.
- **Reduced motion:** nothing stretches, floats or turns; changes are direct.
- **Less transparency:** Flutter has no flag for it. Offer a setting, and pass `GlassTierPolicy(lowPowerMode: true)`.
- **Keyboard:** every control can be reached and shows where it is.
- **Never by colour or light alone:** add a word, an icon or a shape.

## Fast
![Four glass buttons on their own, each with a dashed frame for its own copy of the screen, and below them four in a GlassLayerGroup inside one frame](../screenshots/kit/guide/21-one-copy.webp)

- Put neighbours into one `GlassLayerGroup`: with Impeller they share one copy of the screen.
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
