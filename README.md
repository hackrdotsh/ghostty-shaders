# Ghostty Shaders

[Build the comparison gallery](#build-the-gallery) to browse individual shaders
and ordered stacks in dark and light themes. Start with
`survey afterglow` for a subtle moving map, or `last-train bettercrt` for a
static pixel landscape on a curved screen.

[Backgrounds](#backgrounds) · [Displays](#displays) · [Filters](#filters) · [Cursors](#cursors) · [Regenerate previews](#regenerate-previews)

## Try a shader

Use Ghostty 1.4 or newer. The flake targets `x86_64-linux` and requires Nix
with flakes enabled. From the repository root:

```sh
nix run . -- survey afterglow
nix run . -- firefly cursor_prism bettercrt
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

Start with a background so it sees the original theme colors. Add a cursor
trail before the final display effect so the trail gets the same treatment
as the text. Keep one display effect for sharper small type.

### Home Manager

Once the flake is published, add
`inputs.ghostty-shaders.url = "github:axiom/ghostty-shaders";` to your flake.
Pass `inputs` through `extraSpecialArgs` to your Home Manager module:

```nix
{ inputs, pkgs, ... }:
let
  shaders = inputs.ghostty-shaders.packages.${pkgs.stdenv.hostPlatform.system}.shaders;
in {
  programs.ghostty = {
    enable = true;
    settings.custom-shader = [
      "${shaders}/survey.glsl"
      "${shaders}/afterglow.glsl"
    ];
  };
}
```

`nix build .#shaders` produces a **flat package** (`result/survey.glsl`).
The **source tree** groups files by category (`shaders/backgrounds/survey.glsl`).
Change your module and rebuild rather than editing a generated config.

### Manual installation

Build the flat package, then copy the files you want into
`~/.config/ghostty/shaders/` and add one line per shader in application order:

```sh
nix build .#shaders
mkdir -p ~/.config/ghostty/shaders
cp result/survey.glsl result/afterglow.glsl ~/.config/ghostty/shaders/
```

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

| Shader                                                                                  |
| --------------------------------------------------------------------------------------- |
| [firefly](shaders/backgrounds/firefly.glsl) · Glowing insects over paper-cut pines      |
| [interchange](shaders/backgrounds/interchange.glsl) · Tiny trains on four transit lines |
| [last-train](shaders/backgrounds/last-train.glsl) · Pixel hills by day or night, static |
| [late-shift](shaders/backgrounds/late-shift.glsl) · Office lights and rooftop beacons   |
| [lily-pond](shaders/backgrounds/lily-pond.glsl) · Ripples under lily pads               |
| [night-watch](shaders/backgrounds/night-watch.glsl) · A lighthouse sweeps the bay       |
| [orrery](shaders/backgrounds/orrery.glsl) · A brass dial with six orbiting planets      |
| [outrun](shaders/backgrounds/outrun.glsl) · A rolling grid and striped sunset           |
| [patchwork](shaders/backgrounds/patchwork.glsl) · Geometric quilt, static               |
| [shoal](shaders/backgrounds/shoal.glsl) · Pixel fish and bubbles                        |
| [silk](shaders/backgrounds/silk.glsl) · Two moving ribbons of engraved lines            |
| [survey](shaders/backgrounds/survey.glsl) · Evolving topographic contours               |
| [terrazzo](shaders/backgrounds/terrazzo.glsl) · Isometric mosaic, static                |

## Displays

Use these on their own or **last** to simulate a physical screen. For straight
text with a hint of CRT glow, start with Afterglow.

| Shader                                                                       |
| ---------------------------------------------------------------------------- |
| [afterglow](shaders/displays/afterglow.glsl) · Bowed scanlines and mint glow |
| [aperture](shaders/displays/aperture.glsl) · Vertical RGB grille             |
| [bettercrt](shaders/displays/bettercrt.glsl) · Curved text and scanlines     |
| [pocket](shaders/displays/pocket.glsl) · Teal or olive calculator LCD        |
| [vector-glass](shaders/displays/vector-glass.glsl) · Mint or amber phosphor  |

## Filters

These change the color, texture or geometry of the whole image. Some distort
the text considerably; use `preview` to try them first.

| Shader                                                                             |
| ---------------------------------------------------------------------------------- |
| [low-bit](shaders/filters/low-bit.glsl) · 12-bit color with ordered dithering      |
| [risograph](shaders/filters/risograph.glsl) · Flecked paper and offset inks        |
| [tape-deck](shaders/filters/tape-deck.glsl) · Analog color delay and rolling grain |

## Cursors

Captured during a jump from the prompt toward the bottom right. Keep shader
animation enabled for trails.

Helix, Liftoff, Pawprints, Portals, Prism, Sakura, Score and Zipper stay quiet
while you type. They trigger on a single jump of roughly six columns or
three rows in any direction. Adjust
`MIN_JUMP` at the top of each shader to change the distance in line heights.

| Shader                                                                                                     |
| ---------------------------------------------------------------------------------------------------------- |
| [cursor_blaze](shaders/cursors/cursor_blaze.glsl)                                                          |
| [cursor_helix](shaders/cursors/cursor_helix.glsl) · A beaded double helix twists and unwinds               |
| [cursor_liftoff](shaders/cursors/cursor_liftoff.glsl) · A pixel rocket scatters glowing embers             |
| [cursor_pawprints](shaders/cursors/cursor_pawprints.glsl) · Tiny cat tracks appear one paw at a time       |
| [cursor_portals](shaders/cursors/cursor_portals.glsl) · Twin rings close at departure and arrival          |
| [cursor_prism](shaders/cursors/cursor_prism.glsl) · A rainbow springs across the gap with golden stars     |
| [cursor_sakura](shaders/cursors/cursor_sakura.glsl) · Cherry blossoms unfurl along a branch and drift away |
| [cursor_score](shaders/cursors/cursor_score.glsl) · Each jump writes a new melody on a rippling staff      |
| [cursor_zipper](shaders/cursors/cursor_zipper.glsl) · A brass pull unzips the terminal                     |

## Regenerate previews

On Linux with Nix, render screenshots and recordings in private Xvfb displays:

```sh
nix run .#screenshots --                  # all captures into ./gallery
nix run .#screenshots -- cursor_blaze survey+bettercrt -j 2 --output ./gallery
nix build .#gallery                       # full gallery in the Nix store
```

Each capture uses a private Xvfb display, bundled fonts and software rendering.
No desktop display, host Ghostty config or personal terminal content is used.
Alongside the dark and light PNGs, FFmpeg records a three-second MP4 for each
animated shader or stack. The cursor jumps from the prompt halfway through.

## Build the gallery

```sh
nix build .#site
nix develop --command python3 -m http.server 8000 --bind 127.0.0.1 --directory result
```

Open the [local gallery](http://127.0.0.1:8000/). Serve the built `result/` or
`dist/`, not the source-only `site/` directory: the build adds the catalog,
captures, WebP card thumbnails, ThumbHash placeholders, shader downloads and
licenses alongside the HTML. `result` is a link into the Nix store.

Open a card to see the recording loop and use **Pause** to inspect a frame.
With reduced motion enabled, select **Play** to start the recording.

Use **J**, **↓** or **→** for the next preview and **K**, **↑** or **←** for
the previous one. Navigation wraps within the current search and category.

For a portable copy, create a clean `dist/` directory and run:

```sh
nix build .#site
mkdir -p dist && cp -RL result/. dist/
nix develop --command python3 -m http.server 8000 --bind 127.0.0.1 --directory dist
```

GitHub Actions runs the checks and saves `dist` as a downloadable artifact on
pull requests, pushes to `main` and manual runs. Cloudflare Pages Direct Upload
is planned; the workflow does not deploy.

## Contributing

1. Give each shader a unique filename under `shaders/<category>/`. Preserve
   attribution and document source terms in [CREDITS.md](CREDITS.md).
2. Add metadata and ordered stack recipes to [catalog.json](catalog.json).
   Preview the shader and check its captures against both themes.
3. Run `nix flake check` and build the gallery. Keep generated captures and
   `dist/` out of version control.

Original contributions are dedicated under [CC0 1.0](LICENSE-CC0.txt) to the
extent rights are held. See [third-party terms and unresolved permissions](CREDITS.md)
for BetterCRT and Cursor Blaze.
