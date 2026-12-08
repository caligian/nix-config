{
  user,
  ...
}:
let
  home = "/home/${user}";
  root = "${home}/.user";
  ADMIN = user;
  ADMIN_USER = user;
  ADMIN_HOME = home;
  ADMIN_DIR = root;
  ADMIN_LIB_DIR = "${root}/lib";
  ADMIN_BIN_DIR = "${root}/bin";
  ADMIN_NVIM_DIR = "${root}/nvim";
  ADMIN_SWAY_DIR = "${root}/sway";
  ADMIN_WAYBAR_DIR = "${root}/sway";
  ADMIN_NIXOS_DIR = "${root}/nixos";
  ADMIN_NIXOS_PKGS_DIR = "${root}/nixos/pkgs";
  PYTHONPATH = "${ADMIN_LIB_DIR}/python/common_utils/src";
  PYTHONIOENCODING = "utf-8";
  PERL5LIB = "${ADMIN_LIB_DIR}/perl";
  PERLCRITICRC = "${root}/perlcriticrc";
  PERLTIDY = "${root}/perltidyrc";
  DXVK_CONFIG = "dxgi.maxFramerate=59; d3d9.maxFrameRate=59";
  R_LINTR_LINTER_FILE = "${root}/lintr";
  R_LIBS_USER = "${home}/R/library";
  R_USER_CACHE_DIR = "${home}/.cache/R";
  LOCALE_ARCHIVE = "/run/current-system/sw/lib/locale/locale-archive";
in
{
  inherit
    ADMIN
    ADMIN_USER
    ADMIN_HOME
    ADMIN_DIR
    ;
  inherit ADMIN_SWAY_DIR ADMIN_WAYBAR_DIR;
  inherit ADMIN_LIB_DIR ADMIN_BIN_DIR;
  inherit ADMIN_NVIM_DIR;
  inherit ADMIN_NIXOS_DIR ADMIN_NIXOS_PKGS_DIR;
  inherit PERL5LIB PERLCRITICRC PERLTIDY;
  inherit PYTHONPATH PYTHONIOENCODING;
  inherit R_LINTR_LINTER_FILE R_LIBS_USER R_USER_CACHE_DIR;
  inherit DXVK_CONFIG;
  inherit LOCALE_ARCHIVE;
}
