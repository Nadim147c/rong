{
  self,
  pkgs,
  nixpkgs,
  hjem,
}:
let
  lib = pkgs.lib;
  system = pkgs.stdenv.hostPlatform.system;
  sampleWallpaper = pkgs.writeText "wallpaper.png" "fake-wallpaper-data";

  nixosEval = nixpkgs.lib.nixosSystem {
    inherit system;
    modules = [
      hjem.nixosModules.default
      {
        boot.isContainer = true;
        system.stateVersion = "24.11";

        users.users.tester = {
          isNormalUser = true;
          home = "/home/tester";
        };

        hjem = {
          clobberByDefault = true;
          extraModules = [ self.hjemModules.rong ];

          users.tester = {
            directory = "/home/tester";

            programs.rong = {
              enable = true;
              wallpaper = sampleWallpaper;
              settings = {
                contrast = 0.5;
                darkMode = true;
                paletteSize = 16;
              };
              templates = {
                "waybar.css" = "@define-color accent {{accent}};";
              };
            };
          };
        };

      }
    ];
  };

  cfg = nixosEval.config.hjem.users.tester.programs.rong;
  hjemUser = nixosEval.config.hjem.users.tester;
  configJsonFile = hjemUser.xdg.config.files."rong/config.json".source;
  templateText = hjemUser.xdg.config.files."rong/templates/waybar.css".text;

  assertionsPassed =
    lib.asserts.assertMsg (builtins.elem cfg.package hjemUser.packages) "missing rong package in hjem.users.tester.packages"
    && lib.asserts.assertMsg (
      templateText == "@define-color accent {{accent}};"
    ) "mismatched template text for waybar.css";
in
assert assertionsPassed;
pkgs.runCommand "rong-hjem-module-test"
  {
    nativeBuildInputs = [ pkgs.jq ];
  }
  ''
    test -s "${configJsonFile}" || {
      echo "missing or empty config.json: ${configJsonFile}" >&2
      exit 1
    }

    jq -e '.darkMode == true' "${configJsonFile}" >/dev/null || {
      echo "missing or wrong .darkMode in ${configJsonFile}:" >&2
      jq . "${configJsonFile}" >&2
      exit 1
    }

    jq -e '.paletteSize == 16' "${configJsonFile}" >/dev/null || {
      echo "missing or wrong .paletteSize in ${configJsonFile}:" >&2
      jq . "${configJsonFile}" >&2
      exit 1
    }

    jq -e '.contrast == 0.5' "${configJsonFile}" >/dev/null || {
      echo "missing or wrong .contrast in ${configJsonFile}:" >&2
      jq . "${configJsonFile}" >&2
      exit 1
    }

    touch "$out"
  ''
