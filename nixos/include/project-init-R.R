#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 1) {
  stop("Usage: project-init-R <PROJECT>", call. = FALSE)
}

proj <- args[1]
dirs <- c("R", "scripts", "bin", "data")

for (.dir in dirs) {
  dir.create(
    file.path(proj, .dir),
    recursive = TRUE,
    showWarnings = FALSE
  )
}

message(
  "Initialized R project at: ",
  normalizePath(proj, mustWork = FALSE)
)
