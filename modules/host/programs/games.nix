{config, customLib, lib, pkgs, ...}:

let
  inherit (builtins)
    elem
    filter
    replaceStrings;

  inherit (config.hostConfig) gui;

  inherit (customLib.opts) mkBoolOption;

  inherit (lib)
    mkIf
    mkForce;

  cfg = config.hostConfig.programs.games;
in {
  options.hostConfig.programs.games.enable = mkBoolOption "Games" false;

  config = mkIf (gui.enable && cfg.enable) {
    chaotic.cachyos-eac.enable = true;

    environment.systemPackages = with pkgs; [
      heroic
      prismlauncher
    ];

    hardware.steam-hardware.enable = true;

    programs.steam = {
      enable = true;

      localNetworkGameTransfers.openFirewall = true;
      protontricks.enable = true;
    };

    specialisation."eac".configuration.boot.kernelPackages = mkForce pkgs.linuxPackages_cachyos-eac-bin;

    system.activationScripts."cachyos-eac-bootloader".text = ''
    install -Dm644 \
      ${pkgs.systemd-boot-cachyos-signed}/systemd-bootx64.efi.signed \
      ${lib.escapeShellArg config.boot.loader.efi.efiSysMountPoint}/EFI/cachyos-eac/systemd-bootx64.efi
    '';
  };
}
