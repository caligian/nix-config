{ pkgs, ... }:
(with pkgs; [
  ryzenadj
  winetricks
  dxvk
  cabextract
  p7zip
  vkd3d-proton
  gamescope
  linuxPackages_zen.cpupower
  mono

  (with wineWow64Packages; [
    fonts
    stagingFull
  ])

  (pkgs.writeShellScriptBin "play-retro" ''
    #!/usr/bin/env bash
    export WINE_CPU_TOPOLOGY="4:2,4,8,6"
    exec ${pkgs.systemd}/bin/systemd-run --user --scope \
      -p AllowedCPUs=0,2,4,6 \
      ${pkgs.gamemode}/bin/gamemoderun "$@"
  '')

  (pkgs.writeShellScriptBin "ryzen-boost-end" ''
    #!/usr/bin/env bash
    ${pkgs.procps}/bin/pkill -f "ryzenadj-loop" || true
  '')

  (pkgs.writeShellScriptBin "wine-install" ''
    #!/usr/bin/env
    WINEPREFIX=$HOME/.wine WINE64="$(command -v wine)" winetricks
  '')

  (pkgs.writeShellScriptBin "ryzen-boost-start" ''
    #!/usr/bin/env bash
    if ! ${pkgs.procps}/bin/pgrep -f "ryzenadj-loop" >/dev/null; then
      (
        exec -a ryzenadj-loop ${pkgs.bash}/bin/bash -c '
          while true; do
            ${pkgs.ryzenadj}/bin/ryzenadj --stapm-limit=22000 --fast-limit=25000 --slow-limit=22000 --tctl-temp=85 >/dev/null 2>&1
            sleep 3
          done
        '
      ) &
    fi
  '')
])
