# Ghostty Shaders

Pick a shader below, or [browse 16 tested combinations](Stacks.md). Start with
`survey afterglow` for a subtle moving map, or `last-train bettercrt` for a
static pixel landscape on a curved screen.

[Backgrounds](#backgrounds) · [Displays](#displays) · [Filters](#filters) · [Cursors](#cursors) · [Regenerate previews](#regenerate-previews)

## Try a shader

Use Ghostty 1.4 or newer. The switcher needs Bash 4+ and optionally `fzf`.
From the repository directory:

```sh
./shader.sh preview survey afterglow  # open a temporary window
./shader.sh set survey afterglow      # save these two, in this order
./shader.sh current                   # show the active paths
./shader.sh list                      # list names, paths and previews
./shader.sh off                       # remove the stack
```

Run `./shader.sh preview` without names for the picker. `set` and `off` edit
`~/.config/ghostty/config`; set `GHOSTTY_CONFIG` to use another file.
Reload Ghostty's configuration after saving. The switcher points at files in
this checkout, so keep it in place.

**Upgrading from the flat layout?** Run `./shader.sh current` to see your old
stack, then reapply it with `./shader.sh set` and the same short names.

If Nix manages your config, use `preview` to try stacks and update your
declaration when you update the source pin. For example, `cursor_blaze.glsl`
is now `shaders/cursors/cursor_blaze.glsl` and `bettercrt.glsl` is now
`shaders/displays/bettercrt.glsl`.

For manual installation, copy the files you want into `~/.config/ghostty/shaders/`
and add one line per shader in application order:

```ini
custom-shader = ~/.config/ghostty/shaders/survey.glsl
custom-shader = ~/.config/ghostty/shaders/afterglow.glsl
```

## Backgrounds

These draw in the empty space around your text. Put one **first** in a stack.
The screenshots show Catppuccin Mocha and Latte, left to right. Click a name
for the source or an image for the full-size preview.

Adjust `strength` at the top of a file to soften the effect. Animated backgrounds
default to `speed = 1.15`; set it to `0.0` to freeze the scene. With a fully
static stack, `custom-shader-animation = false` avoids continuous redraws.

| Shader | Dark / light |
| --- | --- |
| [firefly](shaders/backgrounds/firefly.glsl) · Glowing insects over paper-cut pines | ![Firefly](previews/firefly.png) |
| [interchange](shaders/backgrounds/interchange.glsl) · Tiny trains on four transit lines | ![Interchange](previews/interchange.png) |
| [last-train](shaders/backgrounds/last-train.glsl) · Pixel hills by day or night, static | ![Last Train](previews/last-train.png) |
| [late-shift](shaders/backgrounds/late-shift.glsl) · Office lights and rooftop beacons | ![Late Shift](previews/late-shift.png) |
| [lily-pond](shaders/backgrounds/lily-pond.glsl) · Ripples under lily pads | ![Lily Pond](previews/lily-pond.png) |
| [night-watch](shaders/backgrounds/night-watch.glsl) · A lighthouse sweeps the bay | ![Night Watch](previews/night-watch.png) |
| [orrery](shaders/backgrounds/orrery.glsl) · A brass dial with six orbiting planets | ![Orrery](previews/orrery.png) |
| [outrun](shaders/backgrounds/outrun.glsl) · A rolling grid and striped sunset | ![Outrun](previews/outrun.png) |
| [patchwork](shaders/backgrounds/patchwork.glsl) · Geometric quilt, static | ![Patchwork](previews/patchwork.png) |
| [shoal](shaders/backgrounds/shoal.glsl) · Pixel fish and bubbles | ![Shoal](previews/shoal.png) |
| [silk](shaders/backgrounds/silk.glsl) · Two moving ribbons of engraved lines | ![Silk](previews/silk.png) |
| [survey](shaders/backgrounds/survey.glsl) · Evolving topographic contours | ![Survey](previews/survey.png) |
| [terrazzo](shaders/backgrounds/terrazzo.glsl) · Isometric mosaic, static | ![Terrazzo](previews/terrazzo.png) |

## Displays

Use these on their own or **last** to simulate a physical screen. For straight
text with a hint of CRT glow, start with Afterglow.

| Shader | Dark / light |
| --- | --- |
| [afterglow](shaders/displays/afterglow.glsl) · Bowed scanlines and mint glow | ![Afterglow](previews/afterglow.png) |
| [aperture](shaders/displays/aperture.glsl) · Vertical RGB grille | ![Aperture](previews/aperture.png) |
| [bettercrt](shaders/displays/bettercrt.glsl) · Curved text and scanlines | ![BetterCRT](previews/bettercrt.png) |
| [pocket](shaders/displays/pocket.glsl) · Teal or olive calculator LCD | ![Pocket](previews/pocket.png) |
| [vector-glass](shaders/displays/vector-glass.glsl) · Mint or amber phosphor | ![Vector Glass](previews/vector-glass.png) |

## Filters

These change the color, texture or geometry of the whole image. Some distort
the text considerably; use `preview` to try them first.

| Shader | Dark / light |
| --- | --- |
| [low-bit](shaders/filters/low-bit.glsl) · 12-bit color with ordered dithering | ![Low Bit](previews/low-bit.png) |
| [risograph](shaders/filters/risograph.glsl) · Flecked paper and offset inks | ![Risograph](previews/risograph.png) |
| [tape-deck](shaders/filters/tape-deck.glsl) · Analog color delay and rolling grain | ![Tape Deck](previews/tape-deck.png) |

## Cursors

Captured during a jump from the prompt toward the bottom right. Keep shader
animation enabled for trails.

Helix, Liftoff, Pawprints, Portals, Prism, Sakura, Score and Zipper stay quiet
while you type. They trigger on a single jump of roughly six columns or
three rows in any direction. Adjust
`MIN_JUMP` at the top of each shader to change the distance in line heights.

| Shader | Dark / light |
| --- | --- |
| [cursor_blaze](shaders/cursors/cursor_blaze.glsl) | ![Cursor blaze](previews/cursor_blaze.png) |
| [cursor_helix](shaders/cursors/cursor_helix.glsl) · A beaded double helix twists and unwinds | ![Helix](previews/cursor_helix.png) |
| [cursor_liftoff](shaders/cursors/cursor_liftoff.glsl) · A pixel rocket scatters glowing embers | ![Liftoff](previews/cursor_liftoff.png) |
| [cursor_pawprints](shaders/cursors/cursor_pawprints.glsl) · Tiny cat tracks appear one paw at a time | ![Pawprints](previews/cursor_pawprints.png) |
| [cursor_portals](shaders/cursors/cursor_portals.glsl) · Twin rings close at departure and arrival | ![Portals](previews/cursor_portals.png) |
| [cursor_prism](shaders/cursors/cursor_prism.glsl) · A rainbow springs across the gap with golden stars | ![Prism](previews/cursor_prism.png) |
| [cursor_sakura](shaders/cursors/cursor_sakura.glsl) · Cherry blossoms unfurl along a branch and drift away | ![Sakura](previews/cursor_sakura.png) |
| [cursor_score](shaders/cursors/cursor_score.glsl) · Each jump writes a new melody on a rippling staff | ![Score](previews/cursor_score.png) |
| [cursor_zipper](shaders/cursors/cursor_zipper.glsl) · A brass pull unzips the terminal | ![Zipper](previews/cursor_zipper.png) |

## Regenerate previews

On Linux with Nix, run [the screenshot tool](screenshots) from the checkout:

```sh
./screenshots                            # all shaders and documented stacks
./screenshots silk silk+vector-glass     # selected images only
./screenshots -j 1                       # use one virtual display at a time
```

The Nix shebang supplies Ghostty, Fastfetch, Xvfb and ImageMagick. Each
capture uses a private virtual display and a temporary config. No desktop
screenshot or edits to your Ghostty config are needed.

Use a unique filename under `shaders/<category>/` and add a gallery row here.
To register a combination, embed `previews/stacks/first+second.png` in
[Stacks.md](Stacks.md) using the shader names in application order. The tool
reads those image paths when rendering the full gallery.
