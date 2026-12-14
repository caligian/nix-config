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
      "amd_pstate=active"
    ];
    extraModprobeConfig = ''
      options ttm pages_limit=917504
    '';
    initrd.kernelModules = [ ];
  };
}
