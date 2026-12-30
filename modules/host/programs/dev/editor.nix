{config, customLib, lib, pkgs, ...}:

let
  inherit (config.hostConfig.programs) dev;

  inherit (customLib.hjem) configFmt;

  inherit (customLib.opts) mkBoolOption;

  inherit (lib)
    mkIf
    mkMerge;

  cfg = config.hostConfig.programs.dev.editors;

in {
  options.hostConfig.programs.dev.editors = {
    acme = mkBoolOption "ACME text editor (plan9port)" false;
    emacs = mkBoolOption "GNU Emacs" false;
    octave = mkBoolOption "GNU Octave" false;
    vis = mkBoolOption "vis text editor" false;
    zed = mkBoolOption "Zed Editor" false;
  };

  config = mkIf dev.enable (mkMerge [
    (mkIf cfg.acme {
      environment.systemPackages = [ pkgs.plan9port ];
    })
    (mkIf cfg.octave {
      environment.systemPackages = [
        ((pkgs.octave.override { enableQt = true; }).withPackages (opkgs: [ opkgs.control ]))
      ];
    })
    (mkIf cfg.vis {
      environment.systemPackages = [ pkgs.vis ];
    })
    (mkIf cfg.zed {
      environment.systemPackages = [ pkgs.zed-editor ];

      hostConfig.hjem = [{
        xdg.config.files."zed/settings.json" = configFmt pkgs.formats.json "settings.json" {
          auto_update = false;
          disable_ai = true;

          telemetry = {
            diagnostics = false;
            metrics = false;
            anthropic_retention = false;
          };

          ui_font_size = 16;
          buffer_font_size = 16;

          theme = {
            mode = "dark";
            light = "Gruvbox Light";
            dark = "Gruvbox Dark";
          };

          agent = {
            button = false;
            favorite_models = [];
            model_parameters = [];
          };
          collaboration_panel = {
            button = false;
          };
          outline_panel = {
            button = false;
          };
          project_panel = {
            dock = "left";
          };
        };
      }];
    })
  ]);
}
