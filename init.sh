#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
GITHUB_DIR="${XDG_PROJECTS_DIR:-$HOME/Projects}/GitHub"
DOTS_DIR="$GITHUB_DIR/dots-hyprland"

install_pacman_config() {
  echo "Installing pacman configuration..."
  sudo install -Dm644 -- "$ROOT/configs/pacman/pacman.conf" /etc/pacman.conf
  sudo install -Dm644 -- "$ROOT/configs/pacman/mirrorlist" /etc/pacman.d/mirrorlist

  local hook
  for hook in "$ROOT"/configs/pacman/hooks/*.hook; do
    [[ -f "$hook" ]] || continue
    sudo install -Dm644 -- "$hook" "/etc/pacman.d/hooks/$(basename -- "$hook")"
  done
}

build_grub_theme() {
  if pacman -Q grub-theme-takina >/dev/null 2>&1; then
    return 0
  fi

  echo "Building and installing grub-theme-takina..."
  local build_dir
  build_dir="$(mktemp -d)"
  cp -- "$ROOT/configs/grub/PKGBUILD" \
    "$ROOT/configs/grub/grub-theme-takina.install" \
    "$ROOT/configs/grub/Inoue-Takina.tar.gz" \
    "$build_dir/"
  if ! (cd "$build_dir" && makepkg -si --noconfirm); then
    rm -rf -- "$build_dir"
    return 1
  fi
  rm -rf -- "$build_dir"
}

configure_grub_theme() {
  local grub_default="/etc/default/grub"
  local theme="/usr/share/grub/themes/Takina/theme.txt"
  local changed=false

  [[ -f "$grub_default" ]] || return 0

  if grep -qx "GRUB_THEME=\"$theme\"" "$grub_default"; then
    changed=false
  elif grep -q '^GRUB_THEME=' "$grub_default"; then
    sudo sed -i "s|^GRUB_THEME=.*|GRUB_THEME=\"$theme\"|" "$grub_default"
    changed=true
  elif grep -q '^#GRUB_THEME=' "$grub_default"; then
    sudo sed -i "s|^#GRUB_THEME=.*|GRUB_THEME=\"$theme\"|" "$grub_default"
    changed=true
  else
    printf 'GRUB_THEME="%s"\n' "$theme" | sudo tee -a "$grub_default" >/dev/null
    changed=true
  fi

  if [[ "$changed" == true ]] && command -v grub-mkconfig >/dev/null 2>&1 && [[ -d /boot/grub ]]; then
    sudo grub-mkconfig -o /boot/grub/grub.cfg
  fi
}

install_pacman_config
build_grub_theme
configure_grub_theme

if [[ ! -d "$DOTS_DIR/.git" ]]; then
  mkdir -p -- "$GITHUB_DIR"
  git clone https://github.com/satori-5423/dots-hyprland.git "$DOTS_DIR"
fi

if ! sudo snapper -c root get-config &>/dev/null; then
  sudo snapper -c root create-config /
fi

echo "Updating..."
"$ROOT/scripts/config.sh"
"$ROOT/scripts/update.sh"
"$ROOT/scripts/custom.sh"
echo "Update done"

"$ROOT/scripts/start-service.sh"
