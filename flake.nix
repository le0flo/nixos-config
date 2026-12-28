{
  description = "NixOS config";

  outputs = inputs: let
    args = { inherit customLib inputs; };
    customLib = import ./lib { inherit (inputs) nixpkgs; };
  in {
    packages = import ./pkgs args;
    overlays = import ./overlays args;

    nixosModules = import ./modules args;
    nixosConfigurations = (import ./hosts args) // (import ./vms args);
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    nixos-hardware = {
      url = "github:nixos/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hjem = {
      url = "github:feel-co/hjem";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-secrets-host = {
      url = "git+https://github.com/le0flo/nixos-secrets-host";
      flake = false;
    };

    nixos-secrets-vm = {
      url = "git+https://github.com/le0flo/nixos-secrets-vm";
      flake = false;
    };
  };
}
