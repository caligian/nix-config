{
  pkgs,
  ...
}:
{
  hardware = {
    cpu.amd.ryzen-smu.enable = true;
    i2c.enable = true;
    acpilight.enable = true;
    enableRedistributableFirmware = true;
    amdgpu = {
      initrd.enable = true;
      overdrive.enable = true;
      opencl.enable = true;
    };
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [ mesa ];
      extraPackages32 = with pkgs; [ driversi686Linux.mesa ];
    };
    bluetooth = {
      enable = true;
      powerOnBoot = false;
      settings = {
        General = {
          Experimental = true;
        };
      };
    };
    display = {
      edid.linuxhw."VX2457" = [
        "VX2457"
        "2020"
        "Digital"
      ];
      outputs."HDMI-A-0".mode = "e";
    };
  };
}
