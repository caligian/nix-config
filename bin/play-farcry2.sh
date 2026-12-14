#!/usr/bin/env bash

set -euo pipefail

src="$HOME/Games/fc2/bin"
dxvk_config="$ADMIN_DIR/dxvk-profiles/farcry2/dxvk.conf"

[[ ! -d $src ]] && \
  echo "Far Cry 2 is not installed at $src" && \
  exit 1

(
  cd "$src"
  # cp "$dxvk_config" "$src/"
  WINEDLLOVERRIDES="dinput8:n,b" play-retro.sh -- farcry2.exe
)

pwd
