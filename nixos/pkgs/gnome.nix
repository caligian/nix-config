{ pkgs, ... }:
(with pkgs; [
  gnome-tweaks
  gnome-monitor-config
  vicinae
  mutter
  papirus-icon-theme

  (with gnomeExtensions; [
    focus-changer
    appindicator
    caffeine
    shortcuts
    no-overview
    just-perfection
    blur-my-shell
    dash-to-dock
  ])
])
