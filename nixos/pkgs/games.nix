{ pkgs, ... }:
(with pkgs; [
  ryzenadj
  dxvk
  cabextract
  p7zip
  vkd3d-proton
  linuxPackages_zen.cpupower
  mono

  (with wineWow64Packages; [
    fonts
    stagingFull
    waylandFull
  ])
])
