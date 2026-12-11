# Dev flake using tack to supply internal inputs without leaking them into
# user flake inputs.
{
  outputs =
    { self, ... }@args:
    let
      inputs = (import ./../.tack) { overrides = args.tackOverrides or { }; };
      inherit (inputs) nixpkgs home-manager hjem;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = perSystem (pkgs: {
        default = pkgs.callPackage ./package.nix { };
      });

      devShells = perSystem (pkgs: {
        default = (import ./shell.nix) {
          nixpkgs = pkgs;
          nixpkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
        };
      });

      homeModules.rong = import ./home-module.nix self;
      homeModules.default = self.homeModules.rong;

      hjemModules.rong = import ./hjem-module.nix self;
      hjemModules.default = self.hjemModules.rong;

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
