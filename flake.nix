{
  description = "Curated Ghostty shaders and live preview";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      lib = pkgs.lib;
      catalog = builtins.fromJSON (builtins.readFile ./catalog.json);
      shaderIds = lib.attrNames catalog.shaders;
      sourceShaderFiles = lib.concatMap
        (category:
          lib.mapAttrsToList
            (filename: _:
              {
                id = lib.removeSuffix ".glsl" filename;
                inherit category;
              })
            (lib.filterAttrs
              (filename: type: type == "regular" && lib.hasSuffix ".glsl" filename)
              (builtins.readDir (./shaders/${category}))))
        (builtins.attrNames (builtins.readDir ./shaders));
      sourceShaderIds = map (shader: shader.id) sourceShaderFiles;
      shaders =
        assert lib.length sourceShaderIds == lib.length (lib.unique sourceShaderIds);
        assert builtins.sort builtins.lessThan sourceShaderIds == shaderIds;
        assert lib.all
          (shader: catalog.shaders.${shader.id}.category == shader.category)
          sourceShaderFiles;
        pkgs.runCommand "ghostty-shaders" { } ''
        mkdir -p "$out"
        ${lib.concatMapStringsSep "\n" (id:
          let
            category = catalog.shaders.${id}.category;
            source = ./shaders/${category}/${id}.glsl;
          in
          "install -m 0644 ${source} \"$out/${id}.glsl\""
        ) shaderIds}
      '';
      preview = pkgs.writeShellApplication {
        name = "ghostty-shader-preview";
        runtimeInputs = [ pkgs.ghostty pkgs.python3 pkgs.bash ];
        runtimeEnv.SHADER_DIR = "${shaders}";
        text = ''
          exec ${pkgs.python3}/bin/python3 ${./tools/preview.py} "$@"
        '';
      };
      catalogCheck = pkgs.runCommand "catalog-check" {
        nativeBuildInputs = [ pkgs.python3 ];
      } ''
        python ${./tools/check-catalog.py} ${./catalog.json} ${./shaders}
        touch "$out"
      '';
      previewCheck = pkgs.runCommand "preview-check" {
        nativeBuildInputs = [ pkgs.python3 ];
      } ''
        export SHADER_DIR=${shaders}
        python ${./tools/test-preview.py} ${./tools/preview.py} ${./catalog.json}
        touch "$out"
      '';
    in
    {
      packages.${system} = {
        inherit shaders preview;
        default = shaders;
      };

      apps.${system} = {
        preview = {
          type = "app";
          program = "${preview}/bin/ghostty-shader-preview";
        };
        default = self.apps.${system}.preview;
      };

      checks.${system} = {
        catalog = catalogCheck;
        preview = previewCheck;
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [ preview pkgs.bash pkgs.coreutils pkgs.jq pkgs.python3 ];
      };
    };
}
