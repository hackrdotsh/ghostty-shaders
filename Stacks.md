# Ghostty shader stacks

[Browse individual shaders](README.md) · [Quiet](#quiet) · [Retro displays](#retro-displays) · [Print and video](#print-and-video) · [Cursor trails](#cursor-trails)

Start with a background. It needs the original theme colors to tell blank space
from text. Add a cursor trail before the final display effect so the trail
gets the same treatment as the text. Use one display effect to keep small
type sharp.

Each recipe is in application order. For example:

```sh
./shader.sh preview night-watch afterglow
./shader.sh set night-watch afterglow
```

The first command opens a temporary window; the second saves the stack.
The previews show Catppuccin Mocha on the left and Latte on the right.
Open an image at full size to compare scanlines and dithering.

## Quiet

**`night-watch afterglow`** — A warm lighthouse beam and a soft halo. The
scanlines bow slightly while the letters stay straight.

![Night Watch with Afterglow](previews/stacks/night-watch+afterglow.png)

**`silk vector-glass`** — Fine moving ribbons with a storage-tube glow.
Try lowering Silk's `strength` to `0.5` for a dense editor layout.

![Silk with Vector Glass](previews/stacks/silk+vector-glass.png)

**`firefly afterglow`** — The trees stay near the bottom. Small lights
drift through the space around the prompt.

![Firefly with Afterglow](previews/stacks/firefly+afterglow.png)

**`lily-pond pocket`** — Water rings behind a green LCD with raised lettering.

![Lily Pond with Pocket](previews/stacks/lily-pond+pocket.png)

**`survey afterglow`** — Subtle contours and a glow around high-contrast edges.
Compare the shape of the text with the curved version below.

![Survey with Afterglow](previews/stacks/survey+afterglow.png)

## Retro displays

**`survey bettercrt`** — Bends the map and text together like a curved monitor.

![Survey with BetterCRT](previews/stacks/survey+bettercrt.png)

**`orrery bettercrt`** — A mechanical planetarium viewed through curved glass.

![Orrery with BetterCRT](previews/stacks/orrery+bettercrt.png)

**`outrun aperture`** — A moving wireframe road and vertical RGB strips.

![Outrun with Aperture](previews/stacks/outrun+aperture.png)

**`last-train bettercrt`** — Pixel hills with horizontal scanlines. Both
layers are static, so you can turn off continuous redraws.

![Last Train with BetterCRT](previews/stacks/last-train+bettercrt.png)

**`terrazzo aperture`** — A stationary geometric pattern behind a fine
phosphor grille. Another option for a fully static setup.

![Terrazzo with Aperture](previews/stacks/terrazzo+aperture.png)

## Print and video

**`late-shift low-bit`** — Ordered dithering gives the evening sky a limited
palette while keeping the little office windows distinct.

![Late Shift with Low Bit](previews/stacks/late-shift+low-bit.png)

**`shoal tape-deck`** — Swimming fish with slight analog color trails. Freeze
Tape Deck separately with `speed = 0.0` to let only the fish move.

![Shoal with Tape Deck](previews/stacks/shoal+tape-deck.png)

**`patchwork risograph`** — Static textile blocks with warm paper grain
and slightly misaligned ink plates.

![Patchwork with Risograph](previews/stacks/patchwork+risograph.png)

**`interchange risograph`** — A printed transit map with moving trains.

![Interchange with Risograph](previews/stacks/interchange+risograph.png)

## Cursor trails

**`in-game-crt-cursor in-game-crt`** — The companion cursor shader draws
its trail before the CRT pass.

![In-game cursor and CRT](previews/stacks/in-game-crt-cursor+in-game-crt.png)

**`last-train cursor_blaze afterglow`** — A stationary landscape with
animation concentrated on cursor movement.

![Last Train with Cursor Blaze and Afterglow](previews/stacks/last-train+cursor_blaze+afterglow.png)
