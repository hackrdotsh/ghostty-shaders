# Credits and licensing

Original shaders, tools, documentation, and site material in this repository
are dedicated to the public domain under CC0 1.0 Universal, to the extent that
the rights are held by the person applying CC0. This dedication does not cover
third-party material. Each shader retains its source headers; those terms take
precedence for the material they identify.

## Third-party material and unresolved permissions

- **BetterCRT** derives from the Shadertoy shader
  [WsVSzV](https://www.shadertoy.com/view/WsVSzV), distributed under
  Shadertoy's default CC BY-NC-SA 3.0 terms when no other license is specified.
  Its source chain includes April Hall's `retro-terminal.glsl` in
  [m-ahdal/ghostty-shaders](https://github.com/m-ahdal/ghostty-shaders/blob/main/retro-terminal.glsl).
  The inherited edits remove the teal tint and change the screen-edge treatment
  to match Ghostty's background. This repository's local scanline change
  computes the scanline from the warped pixel coordinate, so the lines curve
  with the image. See the notices in `shaders/displays/bettercrt.glsl`.
- **Cursor Blaze** is based on
  [chardskarth's public Gist](https://gist.github.com/chardskarth/95874c54e29da6b5a36ab7b50ae2d088)
  and credits Inigo Quilez's
  [2D distance functions](https://iquilezles.org/articles/distfunctions2d/).
  The Gist has no license declaration, and the cited article does not state a
  reuse license for its code. The upstream
  [hackrdotsh/ghostty-shaders](https://github.com/hackrdotsh/ghostty-shaders)
  repository also has no blanket license. These missing terms do not grant
  permission. Resolve permission or replace the derived portions before
  publication; CC0 here does not cover them.
