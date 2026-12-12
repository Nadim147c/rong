# Dev flake using tack to supply internal inputs without leaking them into
# user flake inputs.
{
  outputs =
    { self, ... }@args:
    let
      inputs = (import ./../.tack) { overrides = args.tackOverrides or { }; };
      inherit (inputs)
        nixpkgs
        home-manager
        hjem
        ;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

    in
    {
      # formatter = perSystem (pkgs: treefmt.mkWrapper pkgs (pkgs (import ./treefmt.nix)));

      packages = perSystem (pkgs: rec {
        default = pkgs.callPackage ./package.nix { };
        rong = default;
        treefmt = (inputs.treefmt.lib.evalModule pkgs ./treefmt.nix).config.build.wrapper;
        nix-rev-sync = pkgs.writers.writeNuBin "nix-rev-sync" /* nu */ ''
          let tack_url = open ./.tack/pins.lock.json | get nixpkgs.url
          nix flake lock --override-input nixpkgs $tack_url
        '';
      });

      devShells = perSystem (pkgs: rec {
        default = (import ./shell.nix) {
          nixpkgs = pkgs;
          nixpkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
        };
        rong = default;
      });

      homeModules = rec {
        rong = import ./home-module.nix self;
        default = rong;
      };

      hjemModules = rec {
        rong = import ./hjem-module.nix self;
        default = rong;
      };

      checks = perSystem (pkgs: {
        rong-home-module = import ./home-module-test.nix {
          inherit self pkgs home-manager;
        };
        rong-hjem-module = import ./hjem-module-test.nix {
          inherit
            self
            pkgs
            hjem
            nixpkgs
            ;
        };
      });
    };
}
