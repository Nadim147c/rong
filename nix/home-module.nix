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
    (import ./options.nix { inherit self pkgs lib; })
  ];

  config = mkIf cfg.enable {
    home.packages = mkIf (cfg.package != null) [ cfg.package ];

    home.activation.generateRongThemes = lib.mkIf (cfg.wallpaper != null) (
      let
        rong = "${cfg.package}/bin/rong";
        state = "${config.xdg.stateHome}/rong/state.json";
      in
      lib.hm.dag.entryAfter [ "checkLinkTargets" ] ''
        if [ -f "${state}" ]; then
          run --silence ${rong} regen $VERBOSE_ARG
        else
          run --silence ${rong} video $VERBOSE_ARG "${cfg.wallpaper}"
        fi
      ''
    );

    xdg.configFile = mkMerge [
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
