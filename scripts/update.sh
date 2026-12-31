#!/usr/bin/env bash
set -euo pipefail

DOTS_DIR="${XDG_PROJECTS_DIR:-$HOME/Projects}/GitHub/dots-hyprland"
HOOK_DIR="/etc/pacman.d/hooks"
HOOKS=("$HOOK_DIR/05-snap-pac-pre.hook" "$HOOK_DIR/zz-snap-pac-post.hook")

if [[ ! -d "$DOTS_DIR" ]]; then
    echo "dots-hyprland not found: $DOTS_DIR" >&2
    exit 1
fi

restore_hooks() {
    sudo rm -f -- "${HOOKS[@]}"
}
trap restore_hooks EXIT

# Disable snap-pac
sudo mkdir -p -- "$HOOK_DIR"
sudo ln -sf /dev/null "${HOOKS[0]}"
sudo ln -sf /dev/null "${HOOKS[1]}"

cd "$DOTS_DIR"
./setup install || true

# Enable snap-pac
sudo rm -f -- "${HOOKS[@]}"
