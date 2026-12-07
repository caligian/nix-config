{ pkgs, ... }:
(with pkgs; [
  gnome-tweaks
  gnome-monitor-config
  vicinae
  mutter
  papirus-icon-theme
])
++ (with pkgs.gnomeExtensions; [
  appindicator
  caffeine
  shortcuts
  no-overview
  vertical-workspaces
  just-perfection
  blur-my-shell
])
