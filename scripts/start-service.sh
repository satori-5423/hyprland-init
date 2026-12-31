#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -eq 0 ]]; then
  echo "Do not run this script as root. Run it as a normal user." >&2
  exit 1
fi
TARGET_USER="$(id -un)"

log() {
  printf '==> %s\n' "$*"
}

has_unit() {
  systemctl cat "$1" >/dev/null 2>&1
}

enable_unit() {
  local unit="$1"
  if has_unit "$unit"; then
    log "Enabling $unit"
    sudo systemctl enable --now "$unit"
  fi
}

disable_unit() {
  local unit="$1"
  if has_unit "$unit" &&
    (systemctl is-enabled --quiet "$unit" 2>/dev/null ||
      systemctl is-active --quiet "$unit" 2>/dev/null); then
    log "Disabling system $unit"
    sudo systemctl disable --now "$unit"
  fi
}

has_user_unit() {
  systemctl --user cat "$1" >/dev/null 2>&1
}

enable_user_unit() {
  local unit="$1"
  if has_user_unit "$unit"; then
    log "Enabling user $unit"
    systemctl --user enable --now "$unit"
  fi
}

add_group() {
  local group="$1"
  if getent group "$group" >/dev/null &&
    ! id -nG "$TARGET_USER" | tr ' ' '\n' | grep -qx "$group"; then
    log "Adding $TARGET_USER to group $group"
    sudo usermod -aG "$group" "$TARGET_USER"
    relogin_required=true
  fi
}

ensure_linger() {
  local linger
  linger="$(loginctl show-user "$TARGET_USER" -p Linger 2>/dev/null | cut -d= -f2 || true)"
  if [[ "$linger" != "yes" ]]; then
    log "Enabling lingering for $TARGET_USER"
    sudo loginctl enable-linger "$TARGET_USER"
  fi
}

relogin_required=false

# NetworkManager, Bluetooth
enable_unit NetworkManager.service
enable_unit bluetooth.service

# Libvirt / QEMU
if has_unit libvirtd.service; then
  enable_unit libvirtd.service
  enable_unit virtlogd.service
  add_group libvirt
  add_group kvm

  # Configure default network
  if sudo virsh net-list --all --name | grep -qx "default"; then
    sudo virsh net-autostart default
    if ! sudo virsh net-list --active --name | grep -qx "default"; then
      sudo virsh net-start default ||
        echo "Warning: failed to start libvirt default network" >&2
    fi
  fi
fi

# Rootless Docker
if command -v dockerd-rootless.sh >/dev/null 2>&1; then
  disable_unit docker.service
  disable_unit docker.socket
  ensure_linger
  enable_user_unit docker.service

  if command -v docker >/dev/null 2>&1; then
    if ! docker context inspect rootless >/dev/null 2>&1; then
      log "Creating rootless Docker context"
      docker context create rootless \
        --description "Rootless Docker ($TARGET_USER)" \
        --docker "host=unix:///run/user/$(id -u)/docker.sock"
    fi
    if [[ "$(docker context show 2>/dev/null || true)" != "rootless" ]]; then
      log "Switching Docker context to rootless"
      docker context use rootless >/dev/null
    fi
  fi
fi

# grub-btrfs
enable_unit grub-btrfsd.service

# Snapper
if command -v snapper >/dev/null 2>&1 &&
  sudo snapper -c root get-config >/dev/null 2>&1; then
  enable_unit snapper-boot.timer
  enable_unit snapper-timeline.timer
  enable_unit snapper-cleanup.timer
fi

if [[ "$relogin_required" == true ]]; then
  log "Group membership changed; log out and back in for it to take effect."
fi
