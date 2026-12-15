# Credits and licensing

Original shaders, tools, documentation, and site material in this repository
are dedicated to the public domain under CC0 1.0 Universal, to the extent that
the rights are held by the person applying CC0. This dedication does not cover
third-party material. Each shader retains its source headers; those terms take
precedence for the material they identify.

## Third-party material and unresolved permissions

The built gallery includes [ThumbHash](https://github.com/evanw/thumbhash):

Copyright (c) 2023 Evan Wallace

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

### Shaders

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
