{config, customLib, lib, pkgs, ...}:

let
  inherit (config.hostConfig) gui;

  inherit (customLib.opts) mkBoolOption;

  inherit (lib)
    mkIf
    mkMerge;

  cfg = config.hostConfig.programs.ext;
in {
  options.hostConfig.programs.ext.enable = mkBoolOption "External devices and systems" false;

  config = mkIf cfg.enable (mkMerge [
    {
      boot.supportedFilesystems = [
        "exfat"
        "ntfs"
        "f2fs"
      ];

      environment.systemPackages = with pkgs; [
        exfat
        ntfs3g
        f2fs-tools
        android-tools
        wine
      ];
    }
    (mkIf gui.enable {
      environment.systemPackages = [ pkgs.scrcpy ];
    })
  ]);
}
