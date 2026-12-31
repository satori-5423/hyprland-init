#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -eq 0 && -z "${SUDO_USER:-}" ]]; then
  echo "Do not run this script as root directly." >&2
  exit 1
fi
TARGET_USER="${SUDO_USER:-$(id -un)}"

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

add_group() {
  local group="$1"
  if getent group "$group" >/dev/null &&
    ! id -nG "$TARGET_USER" | tr ' ' '\n' | grep -qx "$group"; then
    log "Adding $TARGET_USER to group $group"
    sudo usermod -aG "$group" "$TARGET_USER"
    relogin_required=true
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

# Docker
if has_unit docker.service; then
  enable_unit docker.service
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
