#!/usr/bin/env bash

set -euo pipefail

cd $HOME
fd --type d 'shader.*cache' . --exec rm -rf {}
rm -rf ~/.cache/mesa_shader_cache
