{
  self,
  lib,
  pkgs,
  withWallpaper ? true,
  ...
}:
let
  inherit (lib) types mkOption;
  inherit (types)
    attrsOf
    bool
    float
    int
    listOf
    nullOr
    package
    str
    ;

  defaultPkg = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  options.programs.rong = {
    enable = mkOption {
      type = bool;
      default = false;
      description = "Enable rong color generator";
    };

    package = mkOption {
      type = package;
      default = defaultPkg;
      description = "Rong package to use";
    };

    templates = mkOption {
      type = attrsOf str;
      default = { };
      description = "Templates to use";
    };

    settings = mkOption {
      type =
        with types;
        let
          valueType =
            nullOr (oneOf [
              bool
              int
              float
              str
              path
              (attrsOf valueType)
              (listOf valueType)
            ])
            // {
              description = "Rong configuration value";
            };
        in
        valueType;
      default = { };
      description = "Rong configuration settings";
    };
  }
  // lib.optionalAttrs withWallpaper {
    wallpaper = mkOption {
      type = nullOr types.path;
      default = null;
      description = "Wallpaper to use for generating color";
    };
  };
}
