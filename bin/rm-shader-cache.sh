#!/usr/bin/env bash

set -euo pipefail

cd $HOME
fd --type d 'shader.*cache' . --exec rm -rfv {}
[[ -d $HOME/.cache/mesa_shader_cache ]] && rm -rfv ~/.cache/mesa_shader_cache
