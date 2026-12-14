# Setting up user password after the system is functional after first install
# openssl passwd -6
# sudo nano /etc/secrets/{user}
# sudo chown root:root /etc/secrets/{user}
# sudo chmod 600 /etc/secrets/{user}
{
  config,
  lib,
  pkgs,
  options,
  ...
}:
let
  user = "Kerambit";
  utils = import /etc/nixos/utils.nix {
    inherit
      user
      pkgs
      lib
      config
      options
      ;
  };
  source = utils.source;
  qt = source "qt" { };
  nixpkgs = source "nixpkgs" { };
  services = source "services" { };
  security = source "security" { };
  fonts = source "fonts" { };
  boot = source "boot" { };
  xdg = source "xdg" { };
  hardware = source "hardware" { };
  networking = source "networking" { };
  systemd = source "systemd" { };
  programs = source "programs" { };
  environment = source "environment" { };
in
{
  imports = [ "/etc/nixos/hardware-configuration.nix" ];

  # Virtualization
  virtualisation = {
    waydroid.enable = false;
    waydroid.package = pkgs.waydroid-nftables;
  };

  # Datetime settings
  time.timeZone = "Asia/Kolkata";

  # Locale stuff
  i18n = {
    defaultLocale = "en_US.UTF-8";
    supportedLocales = [ "en_US.UTF-8/UTF-8" ];
    inputMethod = {
      enable = false;
      type = "null";
    };
  };

  console = {
    font = "Lat2-Terminus16";
    useXkbConfig = true;
  };

  # User setup
  users.users.${user} = {
    isNormalUser = true;
    hashedPasswordFile = "/etc/secrets/${user}";
    extraGroups = [
      "wheel"
      "network"
      "networkmanager"
      "video"
      "sudo"
      "i2c"
    ];
    packages = with pkgs; [ tree ];
  };

  # Nix settings
  nix = {
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
  };

  powerManagement = {
    enable = true;
    cpuFreqGovernor = "schedutil";
    cpufreq.min = 1200000;
    cpufreq.max = 3800000;
  };

  # DO NOT TOUCH
  system.stateVersion = "25.11";
}
// programs
// services
// security
// environment
// boot
// xdg
// hardware
// networking
// nixpkgs
// qt
// fonts
// systemd
