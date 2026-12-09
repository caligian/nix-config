{ utils, ... }:
let
  mkScriptOverlay = utils.make.overlay.script;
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
      (mkScriptOverlay "pysubstitute" "python3" "substitute.py")
      (mkScriptOverlay "project-init-R" "Rscript" "project-init-R.R")
    ];
  };
}
