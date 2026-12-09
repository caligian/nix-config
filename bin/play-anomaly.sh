#!/usr/bin/env bash

set -euo pipefail

src="$HOME/Games/anomaly/MO2"
dxvk="$ADMIN_DIR/dxvk-profiles/anomaly/dxvk.conf"

[[ ! -d $src ]] && echo "STALKER Anomaly is not installed at $src" && exit 1

(
  cd "$src"
  DXVK_CONFIG="$dxvk" play-retro ModOrganizer.exe
)

pwd
