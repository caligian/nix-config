#!/usr/bin/env bash

set -euo pipefail

src="$HOME/Games/fc2/bin"
dxvk_config="$ADMIN_DIR/dxvk-profiles/farcry2/dxvk.conf"

[[ ! -d $src ]] && echo "Far Cry 2 is not installed at $src" && exit 1

(
  cd "$src"
  DXVK_CONFIG="$dxvk_config" play-retro.sh FarCry2MFLauncher.exe -play
)

pwd
