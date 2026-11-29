{config, customLib, lib, pkgs, ...}:

let
  inherit (customLib.opts)
    mkBoolOption
    mkPortOption
    mkStrOption;

  inherit (lib) mkIf;

  cfg = config.vmConfig.services.git;

  cgitWithLogo = pkgs.cgit.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
    cp ${./git.png} $out/cgit/git.png
    '';
  });
in {
  options.vmConfig.services.git = {
    enable = mkBoolOption "Enable the gitolite and cgit servers" false;
    webPort = mkPortOption "Port of the cgit server" 13001;
    sshPort = mkPortOption "Port of the gitolite server" 13022;
    projectsDir = mkStrOption "Directory of the project storage" "/app/gitolite/projects";
    adminPubkey = mkStrOption "Gitolite admin ssh key" "";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [ pkgs.git ];

    services = {
      cgit."main" = {
        enable = true;
        package = cgitWithLogo;
        user = "git";
        group = "git";

        gitHttpBackend = {
          enable = true;
          checkExportOkFiles = true;
        };
        nginx.virtualHost = "cgit";

        scanPath = "${cfg.projectsDir}/repositories";

        settings = {
          remove-suffix = 1;
          root-title = "Archivio progetti";
          root-desc = ''Una interfaccia per visualizzare tutti i miei progetti'';
          strict-export = "git-daemon-export-ok";
          favicon = "/cgit/git.png";
          logo = "/cgit/git.png";
        };
      };

      gitolite = {
        inherit (cfg) adminPubkey;

        enable = true;
        user = "git";
        group = "git";

        dataDir = cfg.projectsDir;
        description = "Git";
      };

      nginx.virtualHosts."cgit" = {
        serverName = "_";
        listen = [{ addr = "0.0.0.0"; port = cfg.webPort; }];
      };

      openssh.ports = [
        22
        cfg.sshPort
      ];
    };
  };
}
