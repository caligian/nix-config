{
  pkgs,
  ...
}:
{
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 5;
      };
      efi.canTouchEfiVariables = true;
    };
    kernelPackages = pkgs.linuxPackages_zen;
    kernelParams = [
      "nohibernate"
      "iommu=pt"
    ];
    extraModprobeConfig = "";
    initrd.kernelModules = [ ];
  };
}
