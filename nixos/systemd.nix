{
  utils,
  pkgs,
  ...
}:
let
  require-services = utils.require-services;
  myServices = require-services [
    "swayosd-server"
    "mako"
  ];
in
{
  systemd = {
    services."user@".serviceConfig.Delegate = "cpu cpuset io memory pids";
    user = {
      services = myServices;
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
      "L+ /opt/rocm - - - - ${pkgs.rocmPackages.clr}"
      "w /sys/devices/system/cpu/cpufreq/boost - - - - 1"
    ];
  };
}
