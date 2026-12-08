{
  user,
  ...
}:
let
  env = import /etc/nixos/env.nix { inherit user; };
  home = env.ADMIN_HOME;
  root = env.ADMIN_DIR;
  dir = {
    home = home;
    root = root;
    pkgs = env.ADMIN_PKGS_DIR;
    lib = env.ADMIN_LIB_DIR;
    bin = env.ADMIN_BIN_DIR;
    nvim = env.ADMIN_NVIM_DIR;
    nixos = env.ADMIN_NIXOS_DIR;
    nixosPkgs = env.ADMIN_NIXOS_PKGS_DIR;
    sway = env.ADMIN_SWAY_DIR;
    waybar = env.ADMIN_WAYBAR_DIR;
  };
  file = {
    bashrc = env.ADMIN_BASHRC;
    perltidyrc = env.ADMIN_PERLTIDYRC;
    perlcriticrc = env.ADMIN_PERLCRITICRC;
  };
in
{
  user = user;
  home = home;
  root = root;
  dir = dir;
  file = file;
  path = {
    dir = dir;
    file = file;
  };
}
