{
  ...
}:
{
  nixpkgs.config = {
    permittedInsecurePackages = [
      "electron-41.10.7"
    ];
    rocmSupport = true;
    allowUnfree = true;
  };
}
