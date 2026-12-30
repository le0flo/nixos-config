{config, customLib, lib, pkgs, ...}:

let
  inherit (customLib.opts)
    mkBoolOption
    mkPkgsOption;

  inherit (lib)
    mkForce
    mkIf;

  cfg = config.hostConfig.gui;
in {
  imports = [
    ./river
    ./windowmaker

    ./style.nix
  ];

  options.hostConfig.gui = {
    enable = mkBoolOption "Enable gui" false;
    extraFonts = mkPkgsOption "Additional fonts" [];
  };

  config = mkIf cfg.enable {
    fonts.packages = with pkgs; [
      dejavu_fonts
      liberation_ttf
      noto-fonts
      nerd-fonts.iosevka
      nerd-fonts.go-mono
    ] ++ cfg.extraFonts;

    hardware.graphics.enable = true;

    services = {
      dbus.enable = true;
      flatpak.enable = true;
      gnome.gnome-keyring.enable = mkForce false;
      gvfs.enable = true;

      libinput = {
        enable = true;
        mouse.accelProfile = "flat";
      };

      oo7.enable = true;

      xserver = {
        enable = true;

        desktopManager.xterm.enable = false;
        displayManager = {
          lightdm.enable = false;
          startx.enable = true;
        };

        deviceSection = ''
        Option "TearFree" "true"
        Option "DRI" "3"
        '';

        videoDrivers = [ "modesetting" ];

        xkb.layout = "it";
      };
    };

    xdg = {
      icons.enable = true;
      autostart.enable = true;

      portal = {
        enable = true;
        xdgOpenUsePortal = true;
      };
    };
  };
}
