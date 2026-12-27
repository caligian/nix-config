{ pkgs, ... }:
(with pkgs; [
  dxvk
  cabextract
  p7zip
  vkd3d-proton
  mono
  libtheora
  libxml2
  openssl
  libwebp
  libvdpau
  speex
  libdrm
  pipewire
  libpulseaudio
  alsa-lib

  amdctl
  amdgpu_top
  ryzenadj

  (with linuxPackages_zen; [
    cpupower
    amdgpu-i2c
  ])

  (with gst_all_1; [
    gst-plugins-base
    gst-plugins-good
    gst-plugins-bad
    gst-plugins-ugly
    gst-libav
  ])

  (with pkgsi686Linux; [
    pipewire
    libpulseaudio
    alsa-lib
  ])

  winetricks
  (with wineWow64Packages; [
    fonts
    stagingFull
    waylandFull
  ])

  umu-launcher
  cabextract
  unzip

  (pkgs.writeShellScriptBin "install-dlls" ''
    WINE=$(command -v wine) winetricks "$@"
  '')

  (pkgs.writeShellScriptBin "proton-install-dlls" ''
    set -euo pipefail
    exec ${pkgs.umu-launcher}/bin/umu-run ${pkgs.winetricks}/bin/winetricks "$@"
  '')

  lutris
])
