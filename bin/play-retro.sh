#!/usr/bin/env bash

export WINE_CPU_TOPOLOGY="4:2,4,8,6"
systemd-run --user --scope \
  -p CPUQuota=400% \
  -p CPUWeight=200 \
  -p AllowedCPUs=2,4,6,8 \
  gamemoderun wine "$@"
