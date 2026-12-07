{
  lib,
  pkgs,
  ...
}@rest:
let
  gvariant = lib.gvariant;
  gTypes = {
    mkEmptyArray = gvariant.mkEmptyArray;
    mkInt32 = gvariant.mkInt32;
    string = gvariant.type.string;
  };
  utils = import "/etc/nixos/utils.nix" (rest // { inherit lib pkgs; });
  myGnomeKeymaps = utils.setGnomeKeymaps [
    {
      keys = "<Super>slash";
      run = "guake";
      name = "guake";
    }
    {
      keys = "<Super>Return";
      run = "kgx";
      name = "Launch terminal";
    }
    {
      keys = "<Super>b";
      run = "firefox --new-window";
      name = "firefox";
    }
    {
      keys = "<Control><Super>Return";
      run = "nautilus";
      name = "File manager";
    }
    {
      keys = "<Super>c";
      run = "chromium";
      name = "chromium";
    }
    {
      keys = "<Control><Super>l";
      run = "libreoffice";
      name = "libreoffice";
    }
    {
      keys = "<Shift><Super>Return";
      run = "neovide";
      name = "neovide";
    }
    {
      keys = "<Super>space";
      run = "vicinae toggle";
      name = "launcher";
    }
    {
      keys = "<Super>minus";
      run = "ddcutil setvcp 10 - 10";
      name = "Decrease brightness";
    }
    {
      keys = "<Super>equal";
      run = "ddcutil setvcp 10 + 10";
      name = "Increase brightness";
    }
    {
      keys = "Pause";
      run = "/home/Kerambit/.user/bin/scroll-lock-led";
      name = "Turn on keyboard LED";
    }
    {
      keys = "<Super>d";
      run = "gnome-control-center display";
      name = "Launch display settings";
    }
  ];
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
