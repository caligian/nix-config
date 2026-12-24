#!/usr/bin/env bash

set -euo pipefail

trap "powerprofilesctl set balanced" \
  SIGINT \
  SIGHUP \
  SIGABRT \
  SIGQUIT \
  SIGTERM \
  SIGTSTP \
  SIGSEGV \
  SIGPIPE \

# powerprofilesctl set performance
cd /home/Kerambit/Games/stalker-iwp
WINEPREFIX=$HOME/.wine \
  WINE_CPU_TOPOLOGY="5:0,2,4,6,8" \
  systemd-run --user --scope -p AllowedCPUs=0,2,4,6,8 \
  gamemoderun \
  wine Launcher.exe
