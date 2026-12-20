{config, customLib, lib, pkgs, ...}:

let
  inherit (config.services.qbittorrent) profileDir;

  inherit (customLib.opts)
    mkBoolOption
    mkPortOption
    mkStrOption;

  inherit (lib) mkIf mkAfter;

  cfg = config.vmConfig.services.qbittorrent;
in {
  options.vmConfig.services.qbittorrent = {
    enable = mkBoolOption "Enable the qBitTorrent web client" false;
    port = mkPortOption "Port of the qBitTorrent server" 12001;
    envDir = mkStrOption "Environment file directory" "/app/qbittorrent";
    storageDir = mkStrOption "Directory of the qBitTorrent downloads" "/app/qbittorrent/storage";
  };

  config = mkIf cfg.enable {
    services = {
      qbittorrent = {
        enable = true;
        webuiPort = cfg.port;

        serverConfig = {
          LegalNotice.Accepted = true;
          Preferences = {
            Downloads = {
              SavePath = "${cfg.storageDir}/complete";
              TempPath = "${cfg.storageDir}/incomplete";
            };
            WebUI = {
              CSRFProtection = false;
              HostHeaderValidation = false;
              ReverseProxySupportEnabled = true;
            };
          };
        };
      };

      qbit-manage = {
        enable = true;
        environmentFile = "${cfg.envDir}/environment";

        settings.qbt = {
          host = "0.0.0.0:${toString cfg.port}";
          pass = "!ENV QBITTORRENT_PASSWORD";
        };
      };
    };
  };
}
