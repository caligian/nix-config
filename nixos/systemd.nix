{
  utils,
  pkgs,
  ...
}:
let
  inherit (utils) require-services;
  user-services = require-services [
    "swayosd-server"
    "mako"
    "ryzen-boost"
  ];
in
{
  systemd = {
    services."user@".serviceConfig.Delegate = "cpu cpuset io memory pids";
    user = {
      services = user-services;
      settings.Manager = {
        DefaultTimeoutStopSec = 10;
      };
    };
    sleep.settings.Sleep = {
      "AllowSuspend" = "no";
      "AllowHibernation" = "no";
      "AllowHybridSleep" = "no";
      "AllowSuspendThenHibernate" = "no";
    };
    targets = {
      sleep.enable = false;
      suspend.enable = false;
      hibernate.enable = false;
      hybrid-sleep.enable = false;
    };
    tmpfiles.rules = [
      "f /run/ryzen-boost.lock 0640 root users -"
      "L+ /opt/rocm - - - - ${pkgs.rocmPackages.clr}"
    ];
  };
}
