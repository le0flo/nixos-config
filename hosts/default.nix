{customLib, inputs}:

let
  inherit (builtins)
    listToAttrs
    pathExists;

  inherit (customLib.config) listDirs;

  inherit (inputs)
    agenix
    chaotic
    disko
    hjem
    lanzaboote
    nixos-secrets-host
    nixpkgs
    self;

  inherit (nixpkgs.lib)
    nixosSystem
    optional;
in listToAttrs (map (x: {
  name = "host-${x}";
  value = nixosSystem {
    specialArgs = {
      inherit customLib inputs self;

      hostName = x;
      secretsEnc = toString nixos-secrets-host;

      readPubKey = customLib.net.readPubKey (toString nixos-secrets-host);
    };

    modules = [
      agenix.nixosModules.default
      chaotic.nixosModules.default
      disko.nixosModules.default
      hjem.nixosModules.default
      lanzaboote.nixosModules.lanzaboote
      self.nixosModules.host
      ./${x}
    ]
    ++ (optional (pathExists ../password.nix) ../password.nix);
  };
}) (listDirs ./.))
