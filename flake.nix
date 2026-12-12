{
  inputs.nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.xz";
  outputs =
    {
      self,
      nixpkgs,
      ...
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = perSystem (pkgs: rec {
        default = pkgs.callPackage ./nix/package.nix { };
        rong = default;
      });

      homeModules = rec {
        rong = import ./nix/home-module.nix self;
        default = rong;
      };

      hjemModules = rec {
        rong = import ./nix/hjem-module.nix self;
        default = rong;
      };
    };
}
