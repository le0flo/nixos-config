{lib, modulesPath, pkgs, ...}:

{
  imports = [(modulesPath + "/profiles/qemu-guest.nix")];

  nixpkgs.hostPlatform = "x86_64-linux";

  boot = {
    loader = {
      grub = {
        enable = true;
        devices = lib.mkForce [ "/dev/vda" ];
      };

      timeout = 3;
    };

    kernelPackages = pkgs.linuxPackages_latest;
  };
}
