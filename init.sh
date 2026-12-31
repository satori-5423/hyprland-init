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
    sudo install -Dm644 -- "$hook" "/etc/pacman.d/hooks/$(basename -- "$hook")"
  done

  sudo pacman -Sy --noconfirm
}

install_paru() {
  if command -v paru >/dev/null 2>&1; then
    return
  fi

  echo "paru not found, building paru-git from AUR..."
  local build_dir
  build_dir="$(mktemp -d)"
  git clone https://aur.archlinux.org/paru-git.git "$build_dir/paru-git"
  (cd "$build_dir/paru-git" && makepkg -s --noconfirm)
  sudo pacman -U --noconfirm "$build_dir"/paru-git/paru-git-*.pkg.tar.zst
  rm -rf -- "$build_dir"
}

install_packages() {
  echo "Installing packages..."
  if ! command -v lua >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm lua
  fi

  "$ROOT/scripts/pkg" install arch
  install_paru
  # fcitx5-mozc-ut depends on mozc, which mozc-ut provides; install the
  # provider first so paru does not pull in the separate mozc AUR package.
  "$ROOT/scripts/pkg" install aur.essential.mozc
  "$ROOT/scripts/pkg" install aur

  flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  "$ROOT/scripts/pkg" install flatpak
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
  (cd "$build_dir" && makepkg --noconfirm)
  sudo pacman -U --noconfirm "$build_dir"/grub-theme-takina-*.pkg.tar.zst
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
install_packages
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
