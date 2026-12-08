{ pkgs, ... }:
let
  rPkgs = with pkgs.rPackages; [
    shinybusy
    gmailr
    leaflet
    keys
    googlesheets4
    rvest
    shinyjs
    purrr
    DT
    patchwork
    stringdist
    rstudiothemes
    languageserver
    tidyverse
    data_table
    ggplot2
    shiny
    lintr
    tidyr
    RSQLite
    readr
    dbplyr
    argparse
    writexl
    bslib
    rmarkdown
    knitr
    devtools
    testthat
    here
    janitor
    fs
    usethis
    roxygen2
    pkgbuild
    tinytex
    reticulate
    targets
    readxl
  ];
in
pkgs.rWrapper.override {
  packages = rPkgs;
}
