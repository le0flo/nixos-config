{config, customLib, lib, pkgs, ...}:

let
  inherit (builtins) hasAttr;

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
      discord
      heroic
      prismlauncher
    ];

    hardware.steam-hardware.enable = true;

    programs = {
      gpu-screen-recorder = {
        enable = true;
        gtk.enable = true;
      };

      steam = {
        enable = true;

        localNetworkGameTransfers.openFirewall = true;
        protontricks.enable = true;
      };
    };

    specialisation."eac".configuration = {
      boot.kernelPackages = mkForce pkgs.linuxPackages_cachyos-eac-bin;
      services.throttled.enable = mkForce false;
    };

    system.activationScripts = mkIf (hasAttr "eac" config.specialisation) {
      "cachyos-eac-activation".text = let
        esp = config.boot.loader.efi.efiSysMountPoint;

        eac = config.specialisation."eac".configuration;
        eacSystem = eac.system.build.toplevel;
        eacOptions = lib.concatStringsSep " " (
          eac.boot.kernelParams
          ++ [
            "init=${eacSystem}/init"
            "root=fstab"
          ]
          ++ lib.optional
            (eac.boot.resumeDevice != null && eac.boot.resumeDevice != "")
            "resume=${eac.boot.resumeDevice}"
        );
      in ''
      set -eu

      ESP=${lib.escapeShellArg esp}

      mkdir -p $ESP/EFI/cachyos-eac
      mkdir -p $ESP/loader/entries

      install -Dm644 \
        ${pkgs.systemd-boot-cachyos-signed}/systemd-bootx64.efi.signed \
        ${lib.escapeShellArg config.boot.loader.efi.efiSysMountPoint}/EFI/cachyos-eac/systemd-bootx64.efi

      install -Dm644 ${eacSystem}/kernel $ESP/EFI/cachyos-eac/vmlinuz.new
      mv -f $ESP/EFI/cachyos-eac/vmlinuz.new $ESP/EFI/cachyos-eac/vmlinuz

      install -Dm644 ${eacSystem}/initrd $ESP/EFI/cachyos-eac/initrd.new
      mv -f $ESP/EFI/cachyos-eac/initrd.new $ESP/EFI/cachyos-eac/initrd

      cat > $ESP/loader/entries/cachyos-eac.conf.tmp <<'EOF'
      title NixOS CachyOS EAC
      version latest
      linux /EFI/cachyos-eac/vmlinuz
      initrd /EFI/cachyos-eac/initrd
      options ${eacOptions}
      sort-key z-cachyos-eac
      EOF

      mv -f $ESP/loader/entries/cachyos-eac.conf.tmp $ESP/loader/entries/cachyos-eac.conf
      '';
    };
  };
}
