#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

copy_tree() {
  local src="$1" dest="$2"
  if [[ ! -d "$src" ]]; then
    echo "missing config directory: $src" >&2
    return 1
  fi
  mkdir -p -- "$dest"
  cp -a -- "$src/." "$dest/"
}

copy_tree "$ROOT/configs/.config" "$HOME/.config"
copy_tree "$ROOT/configs/.local" "$HOME/.local"
copy_tree "$ROOT/configs/dotfiles" "$HOME"

if command -v fish >/dev/null 2>&1 && command -v chsh >/dev/null 2>&1; then
  fish_path="$(command -v fish)"
  user="$(id -un)"
  current_shell="$(getent passwd "$user" | cut -d: -f7)"
  if [[ "$current_shell" != "$fish_path" ]]; then
    chsh --shell "$fish_path"
  fi
fi

set_gsettings() {
  if ! gsettings set "$1" "$2" "$3" 2>/dev/null; then
    echo "warning: failed to set gsettings $1 $2" >&2
  fi
}

if command -v gsettings >/dev/null 2>&1; then
  set_gsettings org.gnome.desktop.wm.preferences button-layout ':'
  set_gsettings org.gnome.desktop.interface icon-theme 'Papirus'
fi

if command -v kwriteconfig6 >/dev/null 2>&1; then
  kwriteconfig6 --file "$HOME/.config/kdeglobals" --group Icons --key Theme Papirus
fi

# flatpak override --user --talk-name=org.freedesktop.secrets io.github.hkdb.Aerion
