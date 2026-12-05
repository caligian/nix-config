#!/usr/bin/env bash

function symlink() {
  [[ -z $1 ]] && echo "No path provided" && return 1
  [[ -z $2 ]] && echo "No link name provided" && return 1
  ln -sf "$1" "$2"
}

function user-cp() {
  [[ -z $1 ]] && echo "No path provided" && return 1
  local src="~/.user/$1"
  local dst="${2:-./$1}"

  [[ ! -e $src ]] && echo "Invalid path $src" && return 1
  cp -r "$src" "$dst" && return 0 || return 1
}

function user-ln() {
  [[ -z $1 ]] && echo "No path provided" && return 1
  local src="~/.user/$1"
  local dst="${2:-./$1}"

  [[ ! -e $src ]] && echo "Invalid path $src" && return 1
  ln -sf "$src" "$dst" && return 0 || return 1
}

function py() {
  /usr/bin/env python "$@"
}

function ipy() {
  /usr/bin/env ipython "$@"
}

function pip() {
  /usr/bin/env python -m pip "$@"
}

function find-projects() {
  local dir="${1:-./}"
  local depth="${2:-5}"

  [[ -z $dir ]] && echo "No directory provided" && return 1
  [[ ! -d $dir ]] && echo "Nonexistent directory provided $dir" && return 1 

  fd -d "$depth" -H -i -g "*.PROJECT" "$dir" | sed 's/[.]PROJECT$//'
}

function find-projects-in-home() {
  find-projects "$HOME" "$1"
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
  local out="$(find-projects "$HOME" $1 | fzf --prompt "cd project >")"
  if [[ -d "$out" ]]; then
    cd "$out"
    clear
    pwd
  fi
}

function git-clone() {
  local repo="$1"
  local dst="$2"

  [[ -z $repo ]] && echo "No repository URL provided" && return 1
  [[ -z $dst ]] && echo "No destination directory provided" && return 1

  git clone "$repo" "$dst"
}

function git-ls() {
  git ls-files
}

function git-status() {
  git status -s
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
  local dst="${2:-}"
  fname="~/Templates/$fname"

  if [[ -f $fname  ]]; then
    echo "Nonexistent template: $fname"
    return 1
  fi

  cp -v "$fname" "$dst"
}

function loconvert() {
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
  loconvert xlsx "$filename" 
}

function pdf-merge() {
  pdfunite "$@"
}

function pdf-split() {
  local src="$1"
  local from="$2"
  local to="$3"
  local dst="${1%%.pdf}-%d.pdf"

  [[ -z $src ]] || [[ ! -f $src ]] && echo "Nonexistent file: $src" && return 1
  [[ -z $from ]] && echo "No first page provided" && return 1
  [[ -z $to ]] && echo "No last page provided" && return 1

  pdfseparate -f $from -l $to "$src" "$dst"
}

function pdf-slice() {
  local src="$1"
  local from="$2"
  local to="$3"
  local dst="${src%%.pdf}_$from-$to.pdf"

  [[ -z $src ]] || [[ ! -f $src ]] && echo "Nonexistent file: $src" && return 1
  [[ -z $from ]] && echo "No first page provided" && return 1
  [[ -z $to ]] && echo "No last page provided" && return 1

  qpdf "$src" --pages . "$from"-"$to" -- "$dst"
}

function pdf-ocr() {
  local langs="${1:-eng}"
  local src="$2"
  local dst="${2%%.pdf}-ocr.pdf"

  [[ -z $src ]] || [[ ! -f $src ]] && echo "Nonexistent file: $src" && return 1

  ocrmypdf -l "$langs" --force-ocr "$src" "$dst"
}

function pdf-ocr-rm() {
  local src="$1"
  local dst="${1%%.pdf}-no-ocr.pdf"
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
  local src="${1-}"
  [[ -f "$src" ]] || { echo "Nonexistent file: ${src:-<empty>}" >&2; return 1; }

  local size="${2:-10}"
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
  local action="${1:-switch}"
  local -a my_nixos_files
  local -a prev_nixos_files

  pushd .
  cd $ADMIN_DIR/nixos

  mapfile -d $'\n' -t my_nixos_files <<<"$(git ls-files)"
  mapfile -d $'\n' -t prev_nixos_files <<<"$(find /etc/nixos/ -type f -name '*.nix')"

  for file in "${prev_nixos_files[@]}"; do
    if [[ ! $file =~ hardware-configuration ]]; then
      sudo rm -rv "$file" 
    fi
  done

  for file in "${my_nixos_files[@]}"; do
    sudo cp --parents -vr "$file" /etc/nixos/
  done

  popd -1
  sudo nixos-rebuild "$action"
}

function sys-switch-boot() {
  sys-switch-reload "boot"
}

function sys-edit() {
  nvim $ADMIN_DIR/nixos
}

function farcry2() {
  pushd .
  cd ~/Games/fc2/bin
  gamescope -w 1366 -h 768 -W 1920 -H 1080 -S stretch -f --force-grab-cursor -- wine farcry2.exe
  popd -1
}

function bookmark-open() {
  choice="$(perl $ADMIN_DIR/bin/bookmark --list | fzf)"
  if [[ -z $choice ]]; then
    echo "Nothing selected"
    return 1
  else
    choice="${choice/[~]/$HOME}"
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

clip() {
  local action="${1:-paste}"
  shift 2>/dev/null || true

  local desktop="${XDG_CURRENT_DESKTOP,,}"
  local backend

  if [ -n "${SWAYSOCK:-}" ] || [ -n "${WAYLAND_DISPLAY:-}" ] && [[ "$desktop" == *sway* ]]; then
    backend="sway"
  elif [[ "$desktop" == *gnome* ]]; then
    backend="gnome"
  elif [[ "$desktop" == *xfce* ]]; then
    backend="xfce"
  elif [ -n "${WAYLAND_DISPLAY:-}" ]; then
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
      echo "Usage: clip [copy [text]|paste]" >&2
      return 1
      ;;
  esac
}
