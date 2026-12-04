{config, self, ...}:

let
  inherit (config.nixpkgs.hostPlatform) system;
in {
  nixpkgs.overlays = [ self.overlays."${system}" ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    trusted-users = [ "root" "@wheel" ];

    substituters = [ "https://nyx-cache.chaotic.cx/" ];
    trusted-public-keys = [ "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk=" ];
  };

  system.stateVersion = "26.05";
}
