# Ghostty Shaders

Pick a shader below, or [browse 16 tested combinations](Stacks.md). Start with
`survey afterglow` for a subtle moving map, or `last-train bettercrt` for a
static pixel landscape on a curved screen.

[Backgrounds](#backgrounds) · [Displays](#displays) · [Filters](#filters) · [Cursors](#cursors) · [Regenerate previews](#regenerate-previews)

## Try a shader

Use Ghostty 1.4 or newer. From this checkout:

```sh
nix run . -- survey afterglow
nix run .#preview -- ./shaders/displays/bettercrt.glsl
nix run .#preview -- --list
nix run .#preview -- --help
```

Arguments are applied in order; names may include the optional `.glsl`
extension, and explicit paths are resolved from the current directory.
Duplicates are allowed. Running `nix run .` without names opens an unshaded
window. Preview opens a separate Ghostty using your normal config and never
changes it.

**Upgrading from the flat layout?** If your config points into this checkout,
update shader paths to `shaders/<category>/<name>.glsl`.

If Nix manages your config, run `nix run .#preview -- survey bettercrt` to try
a stack, then update your declaration when you update the source pin.

For manual installation, copy the files you want into `~/.config/ghostty/shaders/`
and add one line per shader in application order:

```ini
custom-shader = ~/.config/ghostty/shaders/survey.glsl
custom-shader = ~/.config/ghostty/shaders/afterglow.glsl
```

## Backgrounds

These draw in the empty space around your text. Put one **first** in a stack.
The rendered gallery uses Adventure for dark captures and Tomorrow for light
captures.

Adjust `strength` at the top of a file to soften the effect. Animated backgrounds
default to `speed = 1.15`; set it to `0.0` to freeze the scene. With a fully
static stack, `custom-shader-animation = false` avoids continuous redraws.

| Shader |
| --- |
| [firefly](shaders/backgrounds/firefly.glsl) · Glowing insects over paper-cut pines |
| [interchange](shaders/backgrounds/interchange.glsl) · Tiny trains on four transit lines |
| [last-train](shaders/backgrounds/last-train.glsl) · Pixel hills by day or night, static |
| [late-shift](shaders/backgrounds/late-shift.glsl) · Office lights and rooftop beacons |
| [lily-pond](shaders/backgrounds/lily-pond.glsl) · Ripples under lily pads |
| [night-watch](shaders/backgrounds/night-watch.glsl) · A lighthouse sweeps the bay |
| [orrery](shaders/backgrounds/orrery.glsl) · A brass dial with six orbiting planets |
| [outrun](shaders/backgrounds/outrun.glsl) · A rolling grid and striped sunset |
| [patchwork](shaders/backgrounds/patchwork.glsl) · Geometric quilt, static |
| [shoal](shaders/backgrounds/shoal.glsl) · Pixel fish and bubbles |
| [silk](shaders/backgrounds/silk.glsl) · Two moving ribbons of engraved lines |
| [survey](shaders/backgrounds/survey.glsl) · Evolving topographic contours |
| [terrazzo](shaders/backgrounds/terrazzo.glsl) · Isometric mosaic, static |

## Displays

Use these on their own or **last** to simulate a physical screen. For straight
text with a hint of CRT glow, start with Afterglow.

| Shader |
| --- |
| [afterglow](shaders/displays/afterglow.glsl) · Bowed scanlines and mint glow |
| [aperture](shaders/displays/aperture.glsl) · Vertical RGB grille |
| [bettercrt](shaders/displays/bettercrt.glsl) · Curved text and scanlines |
| [pocket](shaders/displays/pocket.glsl) · Teal or olive calculator LCD |
| [vector-glass](shaders/displays/vector-glass.glsl) · Mint or amber phosphor |

## Filters

These change the color, texture or geometry of the whole image. Some distort
the text considerably; use `preview` to try them first.

| Shader |
| --- |
| [low-bit](shaders/filters/low-bit.glsl) · 12-bit color with ordered dithering |
| [risograph](shaders/filters/risograph.glsl) · Flecked paper and offset inks |
| [tape-deck](shaders/filters/tape-deck.glsl) · Analog color delay and rolling grain |

## Cursors

Captured during a jump from the prompt toward the bottom right. Keep shader
animation enabled for trails.

Helix, Liftoff, Pawprints, Portals, Prism, Sakura, Score and Zipper stay quiet
while you type. They trigger on a single jump of roughly six columns or
three rows in any direction. Adjust
`MIN_JUMP` at the top of each shader to change the distance in line heights.

| Shader |
| --- |
| [cursor_blaze](shaders/cursors/cursor_blaze.glsl) |
| [cursor_helix](shaders/cursors/cursor_helix.glsl) · A beaded double helix twists and unwinds |
| [cursor_liftoff](shaders/cursors/cursor_liftoff.glsl) · A pixel rocket scatters glowing embers |
| [cursor_pawprints](shaders/cursors/cursor_pawprints.glsl) · Tiny cat tracks appear one paw at a time |
| [cursor_portals](shaders/cursors/cursor_portals.glsl) · Twin rings close at departure and arrival |
| [cursor_prism](shaders/cursors/cursor_prism.glsl) · A rainbow springs across the gap with golden stars |
| [cursor_sakura](shaders/cursors/cursor_sakura.glsl) · Cherry blossoms unfurl along a branch and drift away |
| [cursor_score](shaders/cursors/cursor_score.glsl) · Each jump writes a new melody on a rippling staff |
| [cursor_zipper](shaders/cursors/cursor_zipper.glsl) · A brass pull unzips the terminal |

## Regenerate previews

On Linux with Nix, render screenshots in private Xvfb displays:

```sh
nix run .#screenshots --                  # all captures into ./gallery
nix run .#screenshots -- bettercrt survey+bettercrt -j 2 --output ./gallery
nix build .#gallery                       # reproducible full gallery in the Nix store
```

Each capture uses a private Xvfb display, bundled fonts and software rendering.
No desktop display, host Ghostty config or personal terminal content is used.

Register shader metadata in `catalog.json` and document stack recipes in
[Stacks.md](Stacks.md). The capture tool derives its gallery from the catalog.
