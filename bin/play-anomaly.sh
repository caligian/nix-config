#!/usr/bin/env bash

set -euo pipefail

src="$HOME/Games/anomaly/MO2"
dxvk="$ADMIN_DIR/dxvk-profiles/anomaly/dxvk.conf"

if [[ ! -d $src ]]; then
  echo "STALKER Anomaly is not installed at $src"
  exit 1
fi

(
  cd "$src"
  cp "$dxvk" "$src/"
  WINEPREFIX="$src/.wine" GAMEID="umu-0"  gamemoderun gamescope -H 1080 -W 1920 -h 768 -w 1366 -f -r 59.94 umu-run ModOrganizer.exe
)

pwd
