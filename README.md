# Ghostty Shaders

A collection of GLSL shaders for [Ghostty](https://ghostty.org/), with a Nix
package, a live preview launcher, and a [preview gallery](#preview-gallery) for
browsing shaders and comparing stacks in dark and light themes.

## Try a shader

The shaders target Ghostty 1.4 or newer. The Nix flake targets `x86_64-linux`
and requires flakes to be enabled. From the repository root:

```sh
nix run . -- survey afterglow
nix run .#preview -- --list
```

The launcher opens a separate Ghostty window with your usual config and applies
the shaders in the order given. It accepts shader names or paths relative to
your current directory and leaves your config file untouched.

## Install

### Manually

Copy the `.glsl` files you want from [`shaders/`](shaders/) to
`~/.config/ghostty/shaders/`, then add one `custom-shader` line per file to your
Ghostty config, in the order you want them applied:

```ini
custom-shader = ~/.config/ghostty/shaders/survey.glsl
custom-shader = ~/.config/ghostty/shaders/afterglow.glsl
```

Source files are grouped by category (`shaders/backgrounds/survey.glsl`).
`nix build .#shaders` builds a flat package (`result/survey.glsl`).

### Home Manager

Add `inputs.ghostty-shaders.url = "github:axiom/ghostty-shaders";` to your flake
or use `path:/absolute/path/to/ghostty-shaders` for a local checkout. Pass
`inputs` to your Home Manager module through `extraSpecialArgs`:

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

## Preview gallery

Build and serve the gallery locally:

```sh
nix build .#site
nix develop --command python3 -m http.server 8000 --bind 127.0.0.1 --directory result
```

Open [localhost:8000](http://127.0.0.1:8000/). The build adds the catalog,
captures, and shader downloads to the static files in [`site/`](site/).
GitHub Actions also publishes the built site as a downloadable `dist` artifact.
Every push to `main` deploys the same build to GitHub Pages. Set **Settings →
Pages → Build and deployment → Source** to **GitHub Actions** once per repository.

### Binary cache

The public `axiom-ghostty-shaders` Cachix cache can speed up builds. Accept the
flake’s cache settings when prompted. If your Nix daemon ignores these settings,
configure the cache in your system Nix settings; for NixOS:

```nix
nix.settings = {
  extra-substituters = [ "https://axiom-ghostty-shaders.cachix.org" ];
  extra-trusted-public-keys = [
    "axiom-ghostty-shaders.cachix.org-1:LYWDWb52Q1iextRRU36olwvqjAnFQpYU5CAUZma4apI="
  ];
};
```

Maintainer instructions for configuring cache uploads are in
[`CACHIX.md`](CACHIX.md).

## Contributing

- Add shader source under `shaders/<category>/` with a unique filename, and update
  [`catalog.json`](catalog.json), which holds the gallery metadata and stack recipes.
- Preview changes in both themes. Use `nix run .#screenshots -- --help` to see
  capture options. Keep generated captures and `dist/` out of version control.
- Run `nix flake check` and `nix build .#site` before submitting changes.

## License

Original contributions are dedicated under [CC0 1.0](LICENSE-CC0.txt) to the
extent rights are held. See [CREDITS.md](CREDITS.md) for attribution and
third-party terms.
