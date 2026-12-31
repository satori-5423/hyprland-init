#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

copy_override() {
  local src="$ROOT/$1" dest="$HOME/$2"
  if [[ ! -f "$src" ]]; then
    echo "missing config file: $src" >&2
    return 1
  fi
  mkdir -p -- "$(dirname -- "$dest")"
  cp -v -- "$src" "$dest"
}

# kitty
copy_override configs/.config/kitty/kitty.conf .config/kitty/kitty.conf

# fish
copy_override configs/.config/fish/config.fish .config/fish/config.fish

# fontconfig
copy_override configs/.config/fontconfig/fonts.conf .config/fontconfig/fonts.conf
if command -v fc-cache >/dev/null 2>&1; then
  fc-cache -f
fi

# dolphinrc
copy_override configs/.config/dolphinrc .config/dolphinrc
