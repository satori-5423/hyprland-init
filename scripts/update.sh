#!/usr/bin/env bash
set -euo pipefail

DOTS_DIR="${XDG_PROJECTS_DIR:-$HOME/Projects}/GitHub/dots-hyprland"
HOOK_DIR="/etc/pacman.d/hooks"
HOOKS=("$HOOK_DIR/05-snap-pac-pre.hook" "$HOOK_DIR/zz-snap-pac-post.hook")

if [[ ! -d "$DOTS_DIR" ]]; then
  echo "dots-hyprland not found: $DOTS_DIR" >&2
  exit 1
fi

ensure_yay_compat() {
  local paru_path
  paru_path="$(command -v paru || true)"
  if [[ -n "$paru_path" && ! -e /usr/local/bin/yay && ! -L /usr/local/bin/yay ]]; then
    echo "Creating /usr/local/bin/yay -> $paru_path..."
    sudo install -d /usr/local/bin
    sudo ln -s "$paru_path" /usr/local/bin/yay
  fi
}

restore_hooks() {
  sudo rm -f -- "${HOOKS[@]}"
}
trap restore_hooks EXIT

# Disable snap-pac
sudo mkdir -p -- "$HOOK_DIR"
sudo ln -sf /dev/null "${HOOKS[0]}"
sudo ln -sf /dev/null "${HOOKS[1]}"

ensure_yay_compat
cd "$DOTS_DIR"
./setup install || true

# Enable snap-pac
sudo rm -f -- "${HOOKS[@]}"
