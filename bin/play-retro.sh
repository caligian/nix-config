#!/usr/bin/env bash

set -euo pipefail

export WINE_CPU_TOPOLOGY="4:2,4,6,8"
powerprofilesctl set performance

systemd-run --user --scope \
  -p AllowedCPUs=2,4,6,8 \
  gamemoderun \
  gamescope -H 1080 -W 1920 -h 768 -w 1366 -f -r 59.94 --\
  wine "$@"

trap "powerprofilesctl set balanced" \
  SIGINT \
  SIGHUP \
  SIGKILL \
  SIGABRT \
  SIGQUIT \
  SIGTERM \
  SIGTSTP \
  SIGSEGV \
  SIGPIPE \
  SIGSTOP

powerprofilesctl set balanced
