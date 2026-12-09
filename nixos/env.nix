{
  pkgs,
  lib,
  user,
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
  DXVK_CONFIG = "dxgi.maxFrameRate = 60; d3d9.maxFrameRate = 60; dxgi.maxDeviceMemory = 1024; d3d9.maxAvailableMemory = 1024";
  R_LINTR_LINTER_FILE = "${root}/lintr";
  R_LIBS_USER = "${home}/R/library";
  R_USER_CACHE_DIR = "${home}/.cache/R";
  LOCALE_ARCHIVE = "/run/current-system/sw/lib/locale/locale-archive";
  WLR_DRM_NO_DIRECT_SCANOUT = "1";
  GIT_SSL_CAINFO = "/etc/ssl/certs/ca-bundle.crt";
  CURL_CA_BUNDLE = "/etc/ssl/certs/ca-bundle.crt";
  OPENSSL_X509_CERT_FILE = "/etc/ssl/certs/ca-bundle.crt";
  NIX_SSL_CERT_FILE = "/etc/ssl/certs/ca-bundle.crt";
  PATH = lib.mkAfter [
    "${ADMIN_HOME}/bin"
    "${ADMIN_DIR}/bin"
    "${ADMIN_HOME}/.local/bin"
  ];
  GSK_RENDERER = "opengl";
  XDG_DATA_DIRS = lib.mkAfter [ "${pkgs.neovim-unwrapped}/share" ];
  QT_QPA_PLATFORM = "wayland";
  QT_QPA_PLATFORMTHEME = "qt5ct";
  EDITOR = "nvim";
  VISUAL = "gedit";
  BROWSER = "chromium";
  TERMINAL = "terminator";
  NIXPKGS_ALLOW_UNFREE = "1";
  WINE_CPU_TOPOLOGY = "4:2,4,6,8";
in
{
  inherit GSK_RENDERER;
  inherit XDG_DATA_DIRS;
  inherit QT_QPA_PLATFORM;
  inherit QT_QPA_PLATFORMTHEME;
  inherit EDITOR VISUAL;
  inherit BROWSER;
  inherit TERMINAL;
  inherit NIXPKGS_ALLOW_UNFREE;
  inherit WINE_CPU_TOPOLOGY;
  inherit PATH;
  inherit WLR_DRM_NO_DIRECT_SCANOUT;
  inherit GIT_SSL_CAINFO;
  inherit CURL_CA_BUNDLE;
  inherit OPENSSL_X509_CERT_FILE;
  inherit NIX_SSL_CERT_FILE;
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
