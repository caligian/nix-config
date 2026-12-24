{ user, env }:
{
  user = user;
  dir-home = env.ADMIN_HOME;
  dir-root = env.ADMIN_DIR;
  dir-lib = env.ADMIN_LIB_DIR;
  dir-bin = env.ADMIN_BIN_DIR;
  dir-nvim = env.ADMIN_NVIM_DIR;
  dir-nixos = env.ADMIN_NIXOS_DIR;
  dir-nixos-pkgs = env.ADMIN_NIXOS_PKGS_DIR;
  dir-sway = env.ADMIN_SWAY_DIR;
  dir-waybar = env.ADMIN_WAYBAR_DIR;
  file-perltidyrc = env.ADMIN_PERLTIDYRC;
  file-perlcriticrc = env.ADMIN_PERLCRITICRC;
  file-lintr = env.R_LINTR_LINTER_FILE;
}
