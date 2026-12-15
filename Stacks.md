# Ghostty shader stacks

[Browse individual shaders](README.md) · [Quiet](#quiet) · [Retro displays](#retro-displays) · [Print and video](#print-and-video) · [Cursor trails](#cursor-trails)

Start with a background. It needs the original theme colors to tell blank space
from text. Add a cursor trail before the final display effect so the trail
gets the same treatment as the text. Use one display effect to keep small
type sharp.

Each recipe is in application order. For example:

```sh
nix run .#preview -- night-watch afterglow
```

The command opens a temporary window with the selected stack.
Gallery captures use Adventure for dark mode and Tomorrow for light mode.

## Quiet

**`night-watch afterglow`** — A warm lighthouse beam and a soft halo. The
scanlines bow slightly while the letters stay straight.


**`silk vector-glass`** — Fine moving ribbons with a storage-tube glow.
Try lowering Silk's `strength` to `0.5` for a dense editor layout.


**`firefly afterglow`** — The trees stay near the bottom. Small lights
drift through the space around the prompt.


**`lily-pond pocket`** — Water rings behind a green LCD with raised lettering.


**`survey afterglow`** — Subtle contours and a glow around high-contrast edges.
Compare the shape of the text with the curved version below.


## Retro displays

**`survey bettercrt`** — Bends the map and text together like a curved monitor.


**`orrery bettercrt`** — A mechanical planetarium viewed through curved glass.


**`outrun aperture`** — A moving wireframe road and vertical RGB strips.


**`last-train bettercrt`** — Pixel hills with horizontal scanlines. Both
layers are static, so you can turn off continuous redraws.


**`terrazzo aperture`** — A stationary geometric pattern behind a fine
phosphor grille. Another option for a fully static setup.


## Print and video

**`late-shift low-bit`** — Ordered dithering gives the evening sky a limited
palette while keeping the little office windows distinct.


**`shoal tape-deck`** — Swimming fish with slight analog color trails. Freeze
Tape Deck separately with `speed = 0.0` to let only the fish move.


**`patchwork risograph`** — Static textile blocks with warm paper grain
and slightly misaligned ink plates.


**`interchange risograph`** — A printed transit map with moving trains.


## Cursor trails

**`last-train cursor_blaze afterglow`** — A stationary landscape with
animation concentrated on cursor movement.

