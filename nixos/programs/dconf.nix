{
  lib,
  pkgs,
  ...
}@rest:
let
  utils = import "/etc/nixos/utils.nix" (rest // { inherit lib pkgs; });
  gvariant = lib.gvariant;
  gTypes = {
    mkEmptyArray = gvariant.mkEmptyArray;
    mkInt32 = gvariant.mkInt32;
    string = gvariant.type.string;
  };
  myGnomeKeymaps = utils.mkGnomeKeymaps {
    "guake" = [
      "<Super>slash"
      "guake"
    ];
    "Launch terminal" = [
      "<Super>Return"
      "kgx"
    ];
    "firefox" = [
      "<Super>b"
      "firefox --new-window"
    ];
    "File manager" = [
      "<Control><Super>Return"
      "nautilus"
    ];
    "chromium" = [
      "<Super>c"
      "chromium"
    ];
    "libreoffice" = [
      "<Control><Super>l"
      "libreoffice"
    ];
    "neovide" = [
      "<Shift><Super>Return"
      "neovide"
    ];
    "launcher" = [
      "<Super>space"
      "vicinae toggle"
    ];
    "Decrease brightness" = [
      "<Super>minus"
      "ddcutil setvcp 10 - 10"
    ];
    "Increase brightness" = [
      "<Super>equal"
      "ddcutil setvcp 10 + 10"
    ];
    "Turn on keyboard LED" = [
      "Pause"
      "/home/Kerambit/.user/bin/scroll-lock-led"
    ];
    "Launch display settings" = [
      "<Super>d"
      "gnome-control-center display"
    ];
  };
in
{
  dconf.profiles.user.databases = [
    {
      lockAll = true;
      settings = {
        "org/gnome/desktop/interface" = {
          icon-theme = "Papirus";
        };
        "org/gnome/desktop/wm/keybindings" = {
          switch-input-source = gTypes.mkEmptyArray gTypes.string;
          switch-input-source-backward = gTypes.mkEmptyArray gTypes.string;
          show-desktop = gTypes.mkEmptyArray gTypes.string;
        };
        "org/gnome/settings-daemon/plugins/power" = {
          sleep-inactive-ac-type = "nothing";
          sleep-inactive-battery-type = "nothing";
          sleep-inactive-ac-timeout = gTypes.mkInt32 0;
          sleep-inactive-battery-timeout = gTypes.mkInt32 0;
        };
        "org/gnome/shell" = {
          overview-on-all-monitors = true;
          dynamic-workspaces = false;
        };
        "org/gnome/mutter" = {
          workspaces-only-on-primary = false;
        };
        "org/gnome/desktop/wm/preferences" = {
          num-workspaces = lib.gvariant.mkInt32 10;
        };
      }
      // myGnomeKeymaps;
    }
  ];
}
