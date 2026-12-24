{
  utils,
  # lib,
  ...
}:
let
  gvariant = utils.gvariant;
  gvariant-type = gvariant.type;
  make-gnome-keymaps = utils.make-gnome-keymaps;
  gnome-keymaps = utils.require "config/gnome-keymaps" {
    inherit make-gnome-keymaps gvariant gvariant-type;
    path = utils.path;
  };
in
{
  enable = true;
  profiles.gdm.databases = [
    {
      settings."org/gnome/desktop/input-sources" = {
        xkb-options = [ "ctrl:escape" ];
      };
    }
  ];
  profiles.user.databases = [
    {
      lockAll = true;
      settings = {
        "org/gnome/desktop/interface" = {
          icon-theme = "Papirus";
        };
        "org/gnome/desktop/wm/keybindings" = gnome-keymaps.builtin.wm;
        "org/gnome/settings-daemon/plugins/power" = {
          sleep-inactive-ac-type = "nothing";
          sleep-inactive-battery-type = "nothing";
          sleep-inactive-ac-timeout = gvariant.make-int32 0;
          sleep-inactive-battery-timeout = gvariant.make-int32 0;
        };
        "org/gnome/shell" = {
          overview-on-all-monitors = true;
          disable-user-extensions = false;
          dynamic-workspaces = false;
        };
        "org/gnome/mutter" = {
          workspaces-only-on-primary = false;
        };
        "org/gnome/desktop/wm/preferences" = {
          num-workspaces = gvariant.make-int32 5;
        };
      }
      // gnome-keymaps.custom;
    }
  ];

}
