{
  utils,
  pkgs,
  ...
}:
let
  inherit (utils) write-bin get-exe-path make-service;
  ryzenadj-tweaks = write-bin "ryzenadj-tweaks" ''
    #!${pkgs.python3}/bin/python3
    ${builtins.readFile /etc/nixos/include/ryzenadj-play.py}
  '' { };
  ryzen-boost = write-bin "ryzen-boost" ''
    #!${pkgs.runtimeShell}
    set -e
    while true; do
      if ${get-exe-path ryzenadj-tweaks} --is-running; then
        ${get-exe-path pkgs.ryzenadj} \
          --stapm-limit=25000 \
          --fast-limit=28000 \
          --slow-limit=25000 \
          --tctl-temp=80 >/dev/null || true
      fi
      sleep 3
    done
  '' { };
in
make-service (get-exe-path ryzen-boost) {
  PATH = [
    ryzenadj-tweaks
    pkgs.ryzenadj
  ];
  Restart = "on-failure";
  PartOf = [ "graphical-session.target" ];
  After = [ "graphical-session.target" ];
}
