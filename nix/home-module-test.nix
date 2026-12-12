{
  self,
  pkgs,
  home-manager,
}:
let
  lib = pkgs.lib;
  sampleWallpaper = pkgs.writeText "wallpaper.png" "fake-wallpaper-data";

  hmEval = home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [
      self.homeModules.rong
      {
        home.username = "tester";
        home.homeDirectory = "/home/tester";
        home.stateVersion = "24.11";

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
      }
    ];
  };

  cfg = hmEval.config.programs.rong;
  configJsonFile = hmEval.config.xdg.configFile."rong/config.json".source;
  templateText = hmEval.config.xdg.configFile."rong/templates/waybar.css".text;

  assertionsPassed =
    lib.asserts.assertMsg (builtins.elem cfg.package hmEval.config.home.packages) "missing rong package in home.packages"
    && lib.asserts.assertMsg (
      hmEval.config.home.activation ? generateRongThemes
    ) "missing generateRongThemes activation entry"
    && lib.asserts.assertMsg (
      templateText == "@define-color accent {{accent}};"
    ) "mismatched template text for waybar.css";
in
assert assertionsPassed;
pkgs.runCommand "rong-home-module-test"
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

    test -x "${hmEval.config.home.activationPackage}/activate" || {
      echo "missing executable activate script at ${hmEval.config.home.activationPackage}/activate" >&2
      exit 1
    }

    touch "$out"
  ''
