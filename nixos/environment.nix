{
  lib,
  pkgs,
  utils,
  env,
  ...
}:
let
  myPackages = map (name: utils.importpkg name { }) [
    "tex"
    "games"
    "cli"
    "tesseract"
    "vim"
    "neovim012"
    "ide"
    "clipboard"
    "screenshot"
    "linux"
    "gui-apps"
    "perl"
    "python"
    "r"
    "nix"
    "themes"
    "qt"
    "gnome"
  ];
  nativePackages = with pkgs; [
    pysubstitute
    project-init-R
    cantarell-fonts
    dejavu_fonts
    font-awesome
    inconsolata
    inconsolata-lgc
  ];
  packages = lib.flatten (myPackages ++ nativePackages);
in
{
  environment = {
    etc = {
      "xdg/openbox/rc.xml".source = /etc/nixos/include/openbox-rc.xml;
      "xdg/openbox/autostart".source = /etc/nixos/include/openbox-autostart.sh;
    };
    variables = { };
    sessionVariables = env;
    systemPackages = packages;
  };
}
