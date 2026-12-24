{ utils, ... }:
let
  make-overlay-script = utils.make-overlay-script;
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
      (make-overlay-script "pysubstitute" "python3" "substitute.py")
      (make-overlay-script "project-init-R" "Rscript" "project-init-R.R")
    ];
  };
}
