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
            id:
            let
              category = catalog.shaders.${id}.category;
              source = ./shaders/${category}/${id}.glsl;
            in
            "install -m 0644 ${source} \"$out/${id}.glsl\""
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
      renderEnv = ''
        export SHADER_DIR=${shaders}
        export CATALOG_FILE=${./catalog.json}
        export CAPTURE_SCRIPT=${./tools/capture-terminal.py}
        export GHOSTTY_BIN=${pkgs.ghostty}/bin/ghostty
        export XVFB_BIN=${pkgs.xvfb}/bin/Xvfb
        export MAGICK_BIN=${pkgs.imagemagick}/bin/magick
        export FONTCONFIG_FILE=${fontConfig}
        export FONTCONFIG_PATH=${pkgs.fontconfig}/etc/fonts
        export LIBGL_DRIVERS_PATH=${pkgs.mesa}/lib/dri
        export EGL_VENDOR_DIR=${pkgs.mesa}/share/glvnd/egl_vendor.d
      '';
      screenshots = pkgs.writeShellApplication {
        name = "ghostty-screenshots";
        runtimeInputs = renderInputs;
        runtimeEnv = {
          SHADER_DIR = "${shaders}";
          CATALOG_FILE = "${./catalog.json}";
          CAPTURE_SCRIPT = "${./tools/capture-terminal.py}";
          GHOSTTY_BIN = "${pkgs.ghostty}/bin/ghostty";
          XVFB_BIN = "${pkgs.xvfb}/bin/Xvfb";
          MAGICK_BIN = "${pkgs.imagemagick}/bin/magick";
          FONTCONFIG_FILE = "${fontConfig}";
          FONTCONFIG_PATH = "${pkgs.fontconfig}/etc/fonts";
          LIBGL_DRIVERS_PATH = "${pkgs.mesa}/lib/dri";
          EGL_VENDOR_DIR = "${pkgs.mesa}/share/glvnd/egl_vendor.d";
        };
        text = ''
          exec ${pkgs.python3}/bin/python3 ${./tools/screenshots.py} "$@"
        '';
      };
      capture =
        name: recipes:
        pkgs.runCommand "ghostty-capture-${name}"
          {
            nativeBuildInputs = renderInputs;
          }
          ''
            ${renderEnv}
            python3 ${./tools/screenshots.py} -j 2 --output "$out" ${lib.escapeShellArgs recipes}
          '';
      galleryIds = [
        "original"
      ]
      ++ shaderIds
      ++ map (stack: lib.concatStringsSep "+" stack.shaders) catalog.stacks;
      captureBetterCRT = capture "bettercrt" [ "bettercrt" ];
      gallery = capture "gallery" galleryIds;
      thumbhash = pkgs.fetchzip {
        url = "https://registry.npmjs.org/thumbhash/-/thumbhash-0.1.1.tgz";
        hash = "sha256-6oSkPk/dYQ4iVftF22+GNEd3AUbCXEHUjLx5RAQJt6o=";
      };
      thumbnails =
        pkgs.runCommand "ghostty-shaders-thumbnails"
          {
            nativeBuildInputs = [
              pkgs.nodejs
              pkgs.imagemagick
            ];
          }
          ''
            mkdir -p "$out"
            cp ${thumbhash}/thumbhash.js "$out/"
            cp ${./tools/thumbnails.mjs} thumbnails.mjs
            node thumbnails.mjs ${gallery} "$out"
          '';
      site = pkgs.runCommand "ghostty-shaders-site" { } ''
        mkdir -p "$out/shaders" "$out/gallery"
        cp -r ${./site}/. "$out/"
        cp -r ${thumbnails}/. "$out/"
        cp ${./catalog.json} "$out/catalog.json"
        cp -r ${gallery}/. "$out/gallery/"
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
          {
            nativeBuildInputs = renderInputs;
          }
          ''
            ${renderEnv}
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
        capture-bettercrt = captureBetterCRT;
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
