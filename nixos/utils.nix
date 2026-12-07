{
  pkgs,
  lib,
  ...
}@rest:
let
  importFunction = name: import "/etc/nixos/utils/${name}.nix" (rest // { inherit pkgs lib; });
in
{
  mkScriptOverlay = importFunction "mkScriptOverlay";
  setGnomeKeymaps = importFunction "setGnomeKeymaps";
}
