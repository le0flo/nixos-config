{config, customLib, lib, pkgs, ...}:

let
  inherit (builtins) concatStringsSep;

  inherit (customLib.opts)
    mkBoolOption
    mkEnumOption
    mkPortOption
    mkStrOption;

  inherit (lib)
    mkIf
    mkMerge;

  cfg = config.hostConfig.services.statusblocks;
in {
  options.hostConfig.services.statusblocks = {
    enable = mkBoolOption "Statusblocks daemon" false;
    role = mkEnumOption ["monitor" "report"] "Role of the daemon" "monitor";
    vpnInterface = mkStrOption "VPN interface" "";
    address = mkStrOption "IPv4 Address" "127.0.0.1";
    port = mkPortOption "Fetcher's port" 6769;
    portWS = mkPortOption "WebSocket's port" 6967;
    args = mkStrOption "Monitor's argument" "cm";
  };

  config = mkIf cfg.enable (mkMerge [
    {
      environment.systemPackages = [ pkgs.statusblocks ];
      systemd.services."statusblocks" = {
        enable = true;
        description = "Statusblocks daemon";

        wantedBy = ["multi-user.target"];
        after = ["network.target"];
        requires = ["network.target"];

        serviceConfig = {
          Type = "simple";
          ExecStart = concatStringsSep " " [
            "${pkgs.statusblocks}/bin/statusblocks"
            "-o${cfg.args}"
            "-H${cfg.address}"
            "-P${toString cfg.port}"
          ];
        };
      };
    }
    (mkIf (cfg.role == "report") {
      networking.firewall.interfaces."${cfg.vpnInterface}".allowedTCPPorts = [
        cfg.port
        cfg.portWS
      ];

      systemd.services = {
        "statusblocks" = {
          after = [
            "network.target"
            "statusblocks-server.service"
          ];
          requires = [
            "network.target"
            "statusblocks-server.service"
          ];
        };
        "statusblocks-server" = {
          enable = true;
          description = "Statusblocks server daemon";

          wantedBy = ["multi-user.target"];
          after = ["network.target"];
          requires = ["network.target"];

          serviceConfig = {
            Type = "simple";
            ExecStart = concatStringsSep " " [
              "${pkgs.statusblocks}/bin/statusblocks-server"
              "-H${cfg.address}"
              "-P${toString cfg.port}"
              "-p${toString cfg.portWS}"
            ];
          };
        };
      };
    })
  ]);
}
