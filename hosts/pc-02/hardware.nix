{lib, modulesPath, pkgs, ...}:

{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  services = {
    fwupd.enable = true;
    xserver.videoDrivers = lib.mkForce [ "nvidia" ];
  };

  nixpkgs = {
    config.nvidia.acceptLicense = true;
    hostPlatform = "x86_64-linux";
  };

  hardware = {
    cpu.intel.updateMicrocode = true;
    intel-gpu-tools.enable = true;
    nvidia = {
      open = false;
      gsp.enable = false;
      branch = "legacy_580";
    };
  };

  environment.systemPackages = with pkgs; [
    efibootmgr
    sbctl
  ];

  boot = {
    binfmt.emulatedSystems = [ "aarch64-linux" ];

    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
    };

    loader = {
      efi.canTouchEfiVariables = true;

      timeout = 3;

      systemd-boot.enable = lib.mkForce false;
    };

    kernelPackages = pkgs.linuxPackages_latest;
    kernelParams = [
      "boot.shell_on_fail"
      "i8042.nomux=1"
    ];

    initrd.availableKernelModules = [
      "kvm-intel"
      "nvme"
      "sd_mod"
      "sdhci_pci"
      "usb_storage"
      "xhci_pci"
    ];
  };

  disko.devices.disk."main" = {
    device = "/dev/nvme0n1";
    type = "disk";
    
    content = {
      type = "gpt";

      partitions = {
        ESP = {
          type = "EF00";
          size = "1G";

          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };

        swap = {
          size = "4G";

          content = {
            type = "swap";
            discardPolicy = "both";
            resumeDevice = true;
          };
        };
                
        root = {
          size = "100%";

          content = {
            type = "luks";
            name = "cifrato";
            settings.allowDiscards = true;

            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };
        };
      };
    };
  };

  fileSystems."/mnt/giochi" = {
    device = "/dev/disk/by-label/giochi";
    fsType = "ext4";

    options = [
      "nofail"
      "x-systemd.device-timeout=1s"
    ];
  };
}
