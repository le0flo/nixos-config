{config, customLib, lib, pkgs, ...}:

let
  inherit (config.hostConfig) gui;

  inherit (customLib.opts) mkBoolOption;

  inherit (lib)
    mkIf
    mkMerge;

  cfg = config.hostConfig.programs.office;
in {
  options.hostConfig.programs.office.enable = mkBoolOption "Office" false;

  config = mkIf cfg.enable (mkMerge [
    {
      environment.systemPackages = with pkgs; [
        pandoc
        (texliveBasic.withPackages (ps: with ps; [
          metafont
          titling
          setspace
          xcolor
          hyperref
          enumitem
          standalone
          filehook
          svn-prov
          amsfonts
          amsmath
          amstex
          pgf
          tikz-ext
          tikz-3dplot
          booktabs
          footnotehyper
          babel-italian
          hyphen-italian
          gensymb
          psfrag
          soul
          caption
          mdwtools
          subfigure
        ]))
      ];
    }
    (mkIf gui.enable {
      environment.systemPackages = with pkgs; [
        zathura
        libreoffice
        xournalpp
        gnucash
      ];

      hostConfig.hjem = [{
        xdg.mime-apps.default-applications = {
          "application/pdf" = ["org.pwmt.zathura.desktop"];
          "application/vnd.oasis.opendocument.text" = ["libreoffice.desktop"];
          "application/vnd.oasis.opendocument.spreadsheet" = ["libreoffice.desktop"];
          "application/vnd.oasis.opendocument.presentation" = ["libreoffice.desktop"];
          "application/x-xoj" = ["xournalpp.desktop"];
          "application/x-gnucash" = ["gnucash.desktop"];
        };
      }];
    })
  ]);
}
