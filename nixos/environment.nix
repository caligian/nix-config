{
  user,
  lib,
  pkgs,
  ...
}:
let
  utils = import /etc/nixos/utils.nix { inherit user pkgs lib; };
  admin = utils.admin;
  path = admin.path;
  myEnv = admin.env;
  importPackage =
    name:
    import /etc/nixos/pkgs/${name}.nix {
      inherit
        utils
        path
        pkgs
        lib
        ;
      env = admin.env;
    };
  packages =
    (lib.flatten (
      map importPackage [
        "tex"
        "games"
        "cli"
        "tesseract"
        "vim"
        "neovim012"
        "ide"
        "clipboard"
        "screenshot"
        "lutris"
        "linux"
        "gui-apps"
        "perl"
        "python"
        "r"
        "nix"
        "themes"
        "qt"
        "gnome"
      ]
    ))
    ++ (with pkgs; [
      pysubstitute
      project-init-R
      cantarell-fonts
      dejavu_fonts
      font-awesome
      inconsolata
      inconsolata-lgc
    ]);
in
{
  environment = {
    etc = {
      "xdg/openbox/rc.xml".source = /etc/nixos/include/openbox-rc.xml;
      "xdg/openbox/autostart".source = /etc/nixos/include/openbox-autostart.sh;
    };
    variables = { };
    sessionVariables = myEnv;
    systemPackages = packages;
  };
}
