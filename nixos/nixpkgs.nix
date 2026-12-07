{
  pkgs,
  lib,
  ...

}@rest:
let
  utils = import "/etc/nixos/utils.nix" (rest // { inherit pkgs lib; });
  mkScriptOverlay = utils.mkScriptOverlay;
in
{
  nixpkgs = {
    config = {
      permittedInsecurePackages = [
        "electron-41.10.7"
      ];
      rocmSupport = true;
      allowUnfree = true;
    };
    overlays = [
      (mkScriptOverlay "python3" "pysubstitute" "substitute.py")
    ];
  };
}
