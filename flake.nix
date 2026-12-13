{
  description = "lifefetch — hardware era, gaming and local-LLM fit HUD (built from upstream GitHub)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    lifefetch-src = {
      url = "github:bhanuprassad/lifefetch";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      lifefetch-src,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (
        pkgs:
        let
          cargoToml = builtins.fromTOML (builtins.readFile "${lifefetch-src}/Cargo.toml");
        in
        {
          lifefetch = pkgs.rustPlatform.buildRustPackage {
            pname = "lifefetch";
            version = "${cargoToml.package.version}-${lifefetch-src.shortRev or "dirty"}";
            src = lifefetch-src;

            cargoLock.lockFile = "${lifefetch-src}/Cargo.lock";

            nativeBuildInputs = [ pkgs.makeWrapper ];

            postInstall = pkgs.lib.optionalString pkgs.stdenv.isLinux ''
              wrapProgram $out/bin/lifefetch \
                --suffix PATH : ${pkgs.lib.makeBinPath [ pkgs.pciutils ]}
            '';

            meta = {
              description = cargoToml.package.description;
              homepage = "https://github.com/bhanuprassad/lifefetch";
              license = pkgs.lib.licenses.mit;
              mainProgram = "lifefetch";
              platforms = pkgs.lib.platforms.linux ++ pkgs.lib.platforms.darwin;
            };
          };

          default = self.packages.${pkgs.stdenv.hostPlatform.system}.lifefetch;
        }
      );

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = nixpkgs.lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.lifefetch;
        };
      });

      overlays.default = final: _prev: {
        lifefetch = self.packages.${final.stdenv.hostPlatform.system}.lifefetch;
      };
    };
}
