self:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkMerge mkIf;
  cfg = config.programs.rong;
in
{
  imports = [
    (import ./options.nix {
      inherit self pkgs lib;
      withWallpaper = false;
    })
  ];

  config = mkIf cfg.enable {
    packages = mkIf (cfg.package != null) [ cfg.package ];

    xdg.config.files = mkMerge [
      (mkIf (cfg.settings != { }) {
        "rong/config.json" = {
          source = pkgs.writers.writeJSON "rong.json" cfg.settings;
        };
      })

      (mkIf (cfg.templates != { }) (
        mkMerge (
          lib.mapAttrsToList (name: text: {
            "rong/templates/${name}".text = text;
          }) cfg.templates
        )
      ))
    ];
  };
}
