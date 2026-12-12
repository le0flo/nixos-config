{config, customLib, lib, pkgs, ...}:

let
  inherit (config.hostConfig) gui;

  inherit (customLib.opts) mkBoolOption;

  inherit (lib)
    mkIf
    mkMerge;

  cfg = config.hostConfig.programs.media;
in {
  options.hostConfig.programs.media.enable = mkBoolOption "Media" false;

  config = mkIf cfg.enable (mkMerge [
    {
      environment.systemPackages = with pkgs; [
        imagemagick
        ffmpeg
      ];
    }
    (mkIf gui.enable {
      environment.systemPackages = with pkgs; [
        imv
        strawberry
        mpv-unwrapped
        krita
        inkscape
        kid3
      ];

      hostConfig.hjem = [{
        xdg.mime-apps.default-applications = {
          "image/png" = ["imv.desktop"];
          "image/jpeg" = ["imv.desktop"];
          "image/svg+xml" = ["imv.desktop"];
          "audio/mpeg" = ["strawberry.desktop"];
          "audio/flac" = ["strawberry.desktop"];
          "audio/ogg" = ["strawberry.desktop"];
          "audio/opus" = ["strawberry.desktop"];
          "audio/wav" = ["strawberry.desktop"];
          "video/mpeg" = ["mpv.desktop"];
          "video/x-matroska" = ["mpv.desktop"];
        };
      }];
    })
  ]);
}
