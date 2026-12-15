{
  description = "Curated Ghostty shaders and live preview";

  nixConfig = {
    extra-substituters = [ "https://axiom-ghostty-shaders.cachix.org" ];
    extra-trusted-public-keys = [
      "axiom-ghostty-shaders.cachix.org-1:LYWDWb52Q1iextRRU36olwvqjAnFQpYU5CAUZma4apI="
    ];
  };

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.treefmt-nix = {
    url = "github:numtide/treefmt-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      treefmt-nix,
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      lib = pkgs.lib;
      treefmt = treefmt-nix.lib.evalModule pkgs {
        projectRootFile = "flake.nix";
        programs = {
          clang-format.enable = true;
          nixfmt.enable = true;
          prettier.enable = true;
          ruff-format.enable = true;
        };
        settings.formatter.clang-format.options = [
          "--style={BasedOnStyle: WebKit, ReflowComments: Never}"
        ];
      };
      catalog = builtins.fromJSON (builtins.readFile ./catalog.json);
      shaderIds = lib.attrNames catalog.shaders;
      shaderSource = id: ./shaders/${catalog.shaders.${id}.category}/${id}.glsl;
      sourceShaderFiles = lib.concatMap (
        category:
        lib.mapAttrsToList
          (filename: _: {
            id = lib.removeSuffix ".glsl" filename;
            inherit category;
          })
          (
            lib.filterAttrs (filename: type: type == "regular" && lib.hasSuffix ".glsl" filename) (
              builtins.readDir (./shaders/${category})
            )
          )
      ) (builtins.attrNames (builtins.readDir ./shaders));
      sourceShaderIds = map (shader: shader.id) sourceShaderFiles;
      shaders =
        assert lib.length sourceShaderIds == lib.length (lib.unique sourceShaderIds);
        assert builtins.sort builtins.lessThan sourceShaderIds == shaderIds;
        assert lib.all (shader: catalog.shaders.${shader.id}.category == shader.category) sourceShaderFiles;
        pkgs.runCommand "ghostty-shaders" { } ''
          mkdir -p "$out"
          ${lib.concatMapStringsSep "\n" (
            id: "install -m 0644 ${shaderSource id} \"$out/${id}.glsl\""
          ) shaderIds}
        '';
      preview = pkgs.writeShellApplication {
        name = "ghostty-shader-preview";
        runtimeInputs = [
          pkgs.ghostty
          pkgs.python3
          pkgs.bash
        ];
        runtimeEnv.SHADER_DIR = "${shaders}";
        text = ''
          exec ${pkgs.python3}/bin/python3 ${./tools/preview.py} "$@"
        '';
      };
      font = pkgs.nerd-fonts.fantasque-sans-mono;
      fontConfig = pkgs.makeFontsConf { fontDirectories = [ font ]; };
      renderInputs = [
        pkgs.python3
        pkgs.ghostty
        pkgs.bash
        pkgs.coreutils
        pkgs.xvfb
        pkgs.ffmpeg-full # x11grab
        pkgs.imagemagick
        pkgs.mesa
        pkgs.fontconfig
        font
      ];
      renderEnv = {
        CAPTURE_SCRIPT = "${./tools/capture-terminal.py}";
        GHOSTTY_BIN = "${pkgs.ghostty}/bin/ghostty";
        XVFB_BIN = "${pkgs.xvfb}/bin/Xvfb";
        MAGICK_BIN = "${pkgs.imagemagick}/bin/magick";
        FONTCONFIG_FILE = "${fontConfig}";
        FONTCONFIG_PATH = "${pkgs.fontconfig}/etc/fonts";
        LIBGL_DRIVERS_PATH = "${pkgs.mesa}/lib/dri";
        EGL_VENDOR_DIR = "${pkgs.mesa}/share/glvnd/egl_vendor.d";
      };
      screenshots = pkgs.writeShellApplication {
        name = "ghostty-screenshots";
        runtimeInputs = renderInputs;
        runtimeEnv = renderEnv // {
          SHADER_DIR = "${shaders}";
          CATALOG_FILE = "${./catalog.json}";
        };
        text = ''
          exec ${pkgs.python3}/bin/python3 ${./tools/screenshots.py} "$@"
        '';
      };
      recipes = {
        original = [ ];
      }
      // lib.genAttrs shaderIds (id: [ id ])
      // lib.listToAttrs (
        map (stack: lib.nameValuePair (lib.concatStringsSep "+" stack.shaders) stack.shaders) catalog.stacks
      );
      # Keep the full catalog and shader package out of each capture's cache key.
      recipeInputs = ids: ''
        export SHADER_DIR="$PWD/shaders"
        mkdir "$SHADER_DIR"
        ${lib.concatMapStringsSep "\n" (id: "cp ${shaderSource id} \"$SHADER_DIR/${id}.glsl\"") (
          lib.unique ids
        )}
        export CATALOG_FILE=${
          builtins.toFile "recipe.json" (
            builtins.toJSON {
              shaders = lib.genAttrs ids (
                id:
                builtins.intersectAttrs {
                  animated = null;
                  trailDelayMs = null;
                } catalog.shaders.${id}
              );
              stacks = lib.optional (lib.length ids > 1) { shaders = ids; };
            }
          )
        }
      '';
      captures = lib.mapAttrs (
        name: ids:
        pkgs.runCommand "ghostty-capture-${name}" (renderEnv // { nativeBuildInputs = renderInputs; }) ''
          ${recipeInputs ids}
          python3 ${./tools/screenshots.py} --output "$out" ${lib.escapeShellArg name}
        ''
      ) recipes;
      gallery = pkgs.runCommand "ghostty-gallery" { } ''
        mkdir -p "$out/"{dark,light}
        for part in ${lib.concatStringsSep " " (lib.attrValues captures)}; do
          for theme in dark light; do
            ln -s "$part/$theme/"* "$out/$theme/"
          done
        done
      '';
      thumbhash = pkgs.fetchzip {
        url = "https://registry.npmjs.org/thumbhash/-/thumbhash-0.1.1.tgz";
        hash = "sha256-6oSkPk/dYQ4iVftF22+GNEd3AUbCXEHUjLx5RAQJt6o=";
      };
      thumbnails = lib.mapAttrs (
        name: capture:
        pkgs.runCommand "ghostty-thumbnails-${name}"
          {
            nativeBuildInputs = [
              pkgs.nodejs
              pkgs.imagemagick
            ];
          }
          ''
            node ${./tools/thumbnails.mjs} ${capture} "$out" ${thumbhash}/thumbhash.js
          ''
      ) captures;
      site = pkgs.runCommand "ghostty-shaders-site" { } ''
        mkdir -p "$out/shaders" "$out/thumbnails/"{dark,light}
        cp -r ${./site}/. "$out/"
        cp ${thumbhash}/thumbhash.js "$out/"
        hashes=()
        for part in ${lib.concatStringsSep " " (lib.attrValues thumbnails)}; do
          for theme in dark light; do
            ln -s "$part/thumbnails/$theme/"*.webp "$out/thumbnails/$theme/"
          done
          hashes+=("$part/hashes.json")
        done
        ${pkgs.jq}/bin/jq -rs '"export default " + (reduce .[] as $part ({}; . * $part) | tojson) + ";"' \
          "''${hashes[@]}" > "$out/hashes.js"
        cp ${./catalog.json} "$out/catalog.json"
        ln -s ${gallery} "$out/gallery"
        cp -r ${shaders}/. "$out/shaders/"
        cp ${./CREDITS.md} "$out/CREDITS.md"
        ${pkgs.cmark}/bin/cmark ${./CREDITS.md} > "$out/credits.html"
        cp ${./LICENSE} "$out/LICENSE"
        cp ${./LICENSE-CC0.txt} "$out/LICENSE-CC0.txt"
      '';
      catalogCheck =
        pkgs.runCommand "catalog-check"
          {
            nativeBuildInputs = [ pkgs.python3 ];
          }
          ''
            python ${./tools/check-catalog.py} ${./catalog.json} ${./shaders}
            touch "$out"
          '';
      previewCheck =
        pkgs.runCommand "preview-check"
          {
            nativeBuildInputs = [ pkgs.python3 ];
          }
          ''
            export SHADER_DIR=${shaders}
            python ${./tools/test-preview.py} ${./tools/preview.py} ${./catalog.json}
            touch "$out"
          '';
      screenshotsCleanupCheck =
        pkgs.runCommand "screenshots-cleanup-check"
          (
            renderEnv
            // {
              nativeBuildInputs = renderInputs;
            }
          )
          ''
            ${recipeInputs recipes.bettercrt}
            python3 ${./tools/test-screenshots-cleanup.py} ${./tools/screenshots.py}
            touch "$out"
          '';
    in
    {
      packages.${system} = {
        inherit
          shaders
          preview
          screenshots
          gallery
          site
          ;
        default = shaders;
      };

      apps.${system} = {
        preview = {
          type = "app";
          program = "${preview}/bin/ghostty-shader-preview";
        };
        screenshots = {
          type = "app";
          program = "${screenshots}/bin/ghostty-screenshots";
        };
        default = self.apps.${system}.preview;
      };

      formatter.${system} = treefmt.config.build.wrapper;

      checks.${system} = {
        formatting = treefmt.config.build.check self;
        catalog = catalogCheck;
        preview = previewCheck;
        capture-bettercrt = captures.bettercrt;
        screenshots-cleanup = screenshotsCleanupCheck;
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [
          preview
          screenshots
          pkgs.bash
          pkgs.cachix
          pkgs.coreutils
          pkgs.jq
          pkgs.python3
        ]
        ++ renderInputs;
      };
    };
}
