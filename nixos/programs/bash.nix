{
  pkgs,
  env,
  ...
}:
{
  enable = true;
  shellAliases = {
    ls = "ls --color=auto -ctrpA1";
    ll = "ls --color=auto -ctrpA1l";
    symlink = "ln -sf";
    switchr = "sys-switch-reload";
    switchb = "sys-switch-boot";
    docs = "libreoffice --writer";
    sheets = "libreoffice --calc";
    make-readonly = "chmod u-wx";
    make-writeable = "chmod u+w";
    make-executable = "chmod u+x";
    config-bash = "nvim ${env.ADMIN_NIXOS_DIR}/programs/bash.nix";
    config-nvim = "nvim ${env.ADMIN_DIR}/nvim";
    config-programs = "nvim ${env.ADMIN_NIXOS_DIR}/programs.nix";
    config-pkgs = "nvim ${env.ADMIN_NIXOS_DIR}/pkgs";
    config-env = "nvim ${env.ADMIN_NIXOS_DIR}/environment.nix";
    config-services = "nvim ${env.ADMIN_NIXOS_DIR}/services.nix";
    config-systemd = "nvim ${env.ADMIN_NIXOS_DIR}/systemd.nix";
    config-bin = "nvim ${env.ADMIN_DIR}/bin";
    wifi = "nmcli d w";
  };
  interactiveShellInit = ''
    stty -ixon
    gsettings set org.gnome.mutter.keybindings switch-monitor "[]" &>/dev/null

    function pip() {
      ${pkgs.python3}/bin/python -m pip "$@"
    }

    function wifi-list() {
      nmcli -g NAME connection show
    }

    function wifi-autoconnect() {
      local ssid="''${1:-}"

      if [[ -z "$ssid" ]]; then
        echo "Usage: autoconnect-wifi <SSID>" >&2
        return 1
      fi

      if ! nmcli -g NAME connection show | grep -Fxq -- "$ssid"; then
        echo "Error: Connection profile '$ssid' does not exist in NetworkManager." >&2
        return 1
      fi

      sudo nmcli connection modify "$ssid" \
        802-11-wireless-security.psk-flags 0 \
        connection.autoconnect yes || return 1

      nmcli -s -f connection.id,connection.autoconnect,802-11-wireless-security.psk-flags,802-11-wireless-security.psk connection show "$ssid"
    }

    function find-projects() {
      local dir="''${1:-./}"
      local depth="''${2:-5}"

      [[ -z $dir ]] && echo "No directory provided" && return 1
      [[ ! -d $dir ]] && echo "Nonexistent directory provided $dir" && return 1 

      ${pkgs.fd}/bin/fd -d "$depth" -H -i -g "*.PROJECT" "$dir" | sed 's/[.]PROJECT$//'
    }

    function find-projects-in-home() {
      find-projects "${env.ADMIN_HOME}" "$1"
    }

    function cd-project() {
      local out="$(find-projects "$@" | fzf --prompt "cd project >")"
      if [[ -d "$out" ]]; then
        cd "$out"
        clear
        pwd
      fi
    }

    function cd-project-in-home() {
      local out="$(find-projects "${env.ADMIN_HOME}" $1 | fzf --prompt "cd project >")"
      if [[ -d "$out" ]]; then
        cd "$out"
        clear
        pwd
      fi
    }

    function mapkey() {
      local lhs="$1"
      local func="$2"

      [[ -z $lhs ]] && echo "No keys provided" && return 1
      [[ -z $func ]] && echo "No function name provided" && return 1

      bind -x "\"$lhs\": $func"
    }

    function cp-template() {
      local fname="$1"
      local dst="''${2:-}"
      fname="~/Templates/$fname"

      if [[ -f $fname  ]]; then
        echo "Nonexistent template: $fname"
        return 1
      fi

      cp -v "$fname" "$dst"
    }

    function lconvert() {
      [[ -z $1 ]] && echo "No filename provided" && return 1
      [[ ! -f $1 ]] && echo "Nonexistent file: $2" && return 1
      [[ -z $2 ]] && echo "No type defined" && return 1
      libreoffice --convert-to "$2" "$1"
    }

    function json2nix() {
      [[ -z $1 ]] && echo "No JSON file given" && return 1
      [[ ! -f $1 ]] && echo "Nonexistent JSON file: $1" && return 1

      local path="$(realpath "$1")"
      nix eval --impure --expr "builtins.fromJSON (builtins.readFile \"$path\")" | nixfmt -
    }

    function csv2xlsx() {
      local filename="$1"
      [[ ! -f $filename ]] && echo "Invalid filename: $filename" && return 1
      [[ ! $filename =~ csv$ ]] && echo "Not a CSV file: $filename" && return 1
      lconvert xlsx "$filename" 
    }

    function pdf-merge() {
      pdfunite "$@"
    }

    function pdf-split() {
      local src="$1"
      local from="$2"
      local to="$3"
      local dst="''${1%%.pdf}-%d.pdf"

      [[ -z $src ]] || [[ ! -f $src ]] && echo "Nonexistent file: $src" && return 1
      [[ -z $from ]] && echo "No first page provided" && return 1
      [[ -z $to ]] && echo "No last page provided" && return 1

      pdfseparate -f $from -l $to "$src" "$dst"
    }

    function pdf-slice() {
      local src="$1"
      local from="$2"
      local to="$3"
      local dst="''${src%%.pdf}_$from-$to.pdf"

      [[ -z $src ]] || [[ ! -f $src ]] && echo "Nonexistent file: $src" && return 1
      [[ -z $from ]] && echo "No first page provided" && return 1
      [[ -z $to ]] && echo "No last page provided" && return 1

      ${pkgs.qpdf}/bin/qpdf "$src" --pages . "$from"-"$to" -- "$dst"
    }

    function pdf-ocr() {
      local langs="''${1:-eng}"
      local src="$2"
      local dst="''${2%%.pdf}-ocr.pdf"

      [[ -z $src ]] || [[ ! -f $src ]] && echo "Nonexistent file: $src" && return 1

      ocrmypdf -l "$langs" --force-ocr "$src" "$dst"
    }

    function pdf-rm-ocr() {
      local src="$1"
      local dst="''${1%%.pdf}-no-ocr.pdf"
      [[ -z $src ]] || [[ ! -f $src ]] && echo "Nonexistent file: $src" && return 1
      ocrmypdf --mode strip "$src" "$dst"
    }

    function pdf-text() {
      local src="$1"
      [[ -z $src ]] || [[ ! -f $src ]] && echo "Nonexistent file: $src" && return 1
      shift 1
      pdftotext -layout "$src" "$@"
    }

    function pdf-chunk() {
      local src="''${1-}"
      [[ -f "$src" ]] || { echo "Nonexistent file: ''${src:-<empty>}" >&2; return 1; }

      local size="''${2:-10}"
      local total=$(pdfinfo "$src" | awk '/^Pages:/ {print $2}')

      [[ -n "$total" ]] || { echo "Could not determine page count" >&2; return 1; }

      local from=1
      while (( from <= total )); do
        local to=$(( from + size - 1 ))
        (( to > total )) && to=$total
        pdf-slice "$src" "$from" "$to"
        (( from += size ))
      done
    }

    function sys-switch-reload() {
      local action="''${1:-switch}"
      local -a my_nixos_files
      local -a prev_nixos_files

      pushd .
      cd ${env.ADMIN_DIR}/nixos

      mapfile -d $'\n' -t my_nixos_files <<<"$(git ls-files)"
      mapfile -d $'\n' -t prev_nixos_files <<<"$(find /etc/nixos/ -type f -name '*.nix')"

      for file in "''${prev_nixos_files[@]}"; do
        if [[ ! $file =~ hardware-configuration ]]; then
          sudo rm -rv "$file" 
        fi
      done

      for file in "''${my_nixos_files[@]}"; do
        sudo cp --parents -vr "$file" /etc/nixos/
      done

      popd -1
      sudo nixos-rebuild "$action" --show-trace
    }

    function sys-switch-boot() {
      sys-switch-reload "boot"
    }

    function sys-edit() {
      nvim ${env.ADMIN_DIR}/nixos
    }

    function sys-edit-pkgs() {
      nvim ${env.ADMIN_DIR}/nixos/pkgs
    }

    function sys-edit-nvim() {
      nvim ${env.ADMIN_DIR}/nixos/nvim
    }

    function sys-edit-services() {
      nvim ${env.ADMIN_DIR}/nixos/services.nix
    }

    function sys-edit-programs() {
      nvim ${env.ADMIN_DIR}/nixos/programs.nix
    }

    function sys-edit-systemd() {
      nvim ${env.ADMIN_DIR}/nixos/systemd.nix
    }

    function bookmark-open() {
      choice="$(perl ${env.ADMIN_DIR}/bin/bookmark --list | fzf)"
      if [[ -z $choice ]]; then
        echo "Nothing selected"
        return 1
      else
        choice="''${choice/[~]/${env.ADMIN_HOME}}"
      fi

      if [[ -d $choice  ]]; then
        pushd .
        cd "$choice"
      elif [[ -f $choice ]]; then
        if grep -q -E "[.](vim|sh|py|R|pm|pl|nix|txt|md|text|conf|ini|toml|json|config|list|yaml|bashrc|zshrc)$" <<< "$choice"; then
          nvim "$choice"
        elif grep -q -E "[.](xlsx|ods|docx|doc|odt|ppt|pptx|csv)$" <<< "$choice"; then
          libreoffice "$choice"
        else
          xdg-open "$choice"
        fi
      else
        echo "Not implemented" && return 1
      fi
    }

    clipboard() {
      local action="''${1:-paste}"
      shift 2>/dev/null || true

      local desktop="''${XDG_CURRENT_DESKTOP,,}"
      local backend

      if [ -n "''${SWAYSOCK:-}" ] || [ -n "''${WAYLAND_DISPLAY:-}" ] && [[ "$desktop" == *sway* ]]; then
        backend="sway"
      elif [[ "$desktop" == *gnome* ]]; then
        backend="gnome"
      elif [[ "$desktop" == *xfce* ]]; then
        backend="xfce"
      elif [ -n "''${WAYLAND_DISPLAY:-}" ]; then
        backend="sway"
      else
        backend="xfce"
      fi

      case "$action" in
        copy)
          local data
          if [ "$#" -gt 0 ]; then
            data="$*"
          else
            data="$(cat)"
          fi

          case "$backend" in
            gnome)
              printf '%s' "$data" | gpaste-client --use-index get 0
              ;;
            sway)
              printf '%s' "$data" | wl-copy
              ;;
            xfce)
              printf '%s' "$data" | xsel -b -i
              ;;
          esac
          ;;
        paste)
          case "$backend" in
            gnome)
              gpaste-client
              ;;
            sway)
              wl-paste --no-newline
              ;;
            xfce)
              xsel -b -o
              ;;
          esac
          ;;
        *)
          echo "Usage: clipboard [copy [text]|paste]" >&2
          return 1
          ;;
      esac
    }

    bind -x '"\C-?":"cd-project-in-home"' 
    if [[ -f ${env.ADMIN_HOME}/.bashrc ]] then
      source ${env.ADMIN_HOME}/.bashrc
    fi
  '';
}
