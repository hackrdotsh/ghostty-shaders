## Daily drivers

These shaders use Ghostty 1.4's theme colors. Each has a
`strength` at the top; try `0.5` for half the effect or `0.0` for the original.

| Shader | Look |
| --- | --- |
| `afterglow.glsl` | Curved scanlines and a mint phosphor halo, with straight text |
| `aperture.glsl` | Vertical RGB phosphor strips and shaded monitor glass |
| `risograph.glsl` | Warm paper, halftone dots and a tiny red/cyan print offset |
| `pocket.glsl` | Raised LCD lettering on teal or olive glass |

### Stackable backgrounds

Put the artwork first so it can recognize the terminal background before
the next shader changes its color. Then add a finish such as `afterglow`
or `bettercrt` to the whole scene.

```sh
./shader.sh set night-watch afterglow
./shader.sh set survey bettercrt
./shader.sh set outrun aperture
```

Or use two `custom-shader` lines in the same order in your Ghostty config.

| Background | Motion |
| --- | --- |
| `survey.glsl` | Contours slowly change shape beneath fixed survey crosses |
| `orrery.glsl` | Six planets orbit a brass dial at different speeds |
| `night-watch.glsl` | A lighthouse beam sweeps over rippling water |
| `lily-pond.glsl` | Ripples spread beneath lily pads and a flower |
| `last-train.glsl` | Static pixel hills under a sun or a crescent moon and stars |
| `interchange.glsl` | Tiny trains follow four colored routes through a transit map |
| `firefly.glsl` | Lantern bugs drift and pulse over cut-paper evergreens |
| `outrun.glsl` | A perspective grid rolls toward a striped sunset |
| `patchwork.glsl` | Static quilt of arcs, stripes and petals in theme colors |

Animated backgrounds default to `speed = 1.15`. Set it to `0.0` to freeze
the scene or `1.0` for the original pace. Ghostty animates focused terminals by default. For a completely
static stack, set `custom-shader-animation = false` to avoid continuous redraws.

## Installation

Clone the repository:

```sh
git clone --depth 1 https://github.com/hackr-sh/ghostty-shaders
cd ghostty-shaders
```

Copy your preferred shader file to the Ghostty config directory:

```sh
cp <your-choice>.glsl ~/.config/ghostty/shaders/shader.glsl
```

Add the following line to your `~/.config/ghostty/config` file to enable the custom shader:

```ini
custom-shader = ~/.config/ghostty/shaders/shader.glsl
```
