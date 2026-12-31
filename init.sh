#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
GITHUB_DIR="${XDG_PROJECTS_DIR:-$HOME/Projects}/GitHub"
DOTS_DIR="$GITHUB_DIR/dots-hyprland"

if [[ ! -d "$DOTS_DIR/.git" ]]; then
    mkdir -p -- "$GITHUB_DIR"
    git clone https://github.com/satori-5423/dots-hyprland.git "$DOTS_DIR"
fi

if ! sudo snapper -c root get-config &>/dev/null; then
    sudo snapper -c root create-config /
fi

sudo systemctl enable --now grub-btrfsd

echo "Updating..."
"$ROOT/scripts/config.sh"
"$ROOT/scripts/update.sh"
"$ROOT/scripts/custom.sh"
echo "Update done"
