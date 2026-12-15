## Daily drivers

These five use Ghostty 1.4's theme colors. Try one at a time. Each has a
`strength` at the top; try `0.5` for half the effect or `0.0` for the original.

| Shader | Look |
| --- | --- |
| `afterglow.glsl` | Curved scanlines and a mint phosphor halo, with straight text |
| `risograph.glsl` | Warm paper, halftone dots and a tiny red/cyan print offset |
| `pocket.glsl` | Raised LCD lettering on teal or olive glass |
| `survey.glsl` | Topographic contours and survey crosses in the negative space |
| `last-train.glsl` | Pixel hills under a sun or a crescent moon and stars |

All five are static. If you only use static shaders, set
`custom-shader-animation = false` to avoid continuous redraws.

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
