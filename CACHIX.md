# Cachix maintainer notes

The `axiom-ghostty-shaders` cache is public and configured as a flake
substituter in `flake.nix`. Its public signing key is not a secret. The cache's
private write token must never be committed or printed in logs.

## Gallery reuse

Each shader and ordered stack has its own capture and thumbnail builds. Capture
inputs include the recipe's GLSL files, `animated` flags and optional
`trailDelayMs` overrides (default 45 ms). Editing titles or descriptions only
updates the site. Changes to shared capture tools can invalidate all captures.

The gallery and site link to cached media. Use `cp -RL result/. dist/` after
`nix build .#site` to make a standalone copy, as the Pages workflow does.
Use `nix build --dry-run .#site` to inspect cache misses.

## GitHub Actions

The `pages.yml` workflow gives pushes to `main` the `production` environment;
pull requests and manual runs use `ci`. Restrict the `production` environment
to the `main` branch and add a cache-scoped write token as its
`CACHIX_AUTH_TOKEN` environment secret:

```sh
gh secret set CACHIX_AUTH_TOKEN --env production
```

Only the push to `main` receives the token, so PRs and manual runs can use the
public cache but cannot publish to it.

## Pushing local builds

Run `nix develop`, then paste a cache-scoped write token at the hidden prompt.
The token is passed only to `cachix push`:

```sh
read -rsp 'Cachix write token: ' token
nix build --no-link --print-out-paths .#shaders .#gallery .#site |
  CACHIX_AUTH_TOKEN="$token" cachix push axiom-ghostty-shaders
unset token
```

Do not put the token in shell history, repository files, or a persistent
environment variable.
