{
  lib,
  pkgs,
}:

let
  inherit (builtins)
    attrNames
    filter
    readDir
    readFile;

  inherit (lib)
    genAttrs
    makeScope
    removeSuffix;

  scripts-packages = _: genAttrs (map
    (x: removeSuffix ".sh" x)
    (filter (x: x != "default.nix") (attrNames (readDir ./.))))
    (name: pkgs.writeShellScriptBin "${name}" "${readFile ./${name}.sh}");
in makeScope pkgs.newScope scripts-packages
