return {
  core = {
    "base", "base-devel", "bluez", "bluez-utils", "btrfs-progs", "dkms",
    "efibootmgr", "grub", "grub-btrfs", "linux-firmware", "linux-zen",
    "linux-zen-headers", "networkmanager", "pipewire", "pipewire-alsa",
    "snap-pac", "snapper", "sof-firmware", "zram-generator",
  },
  essential = {
    "flatpak", "fcitx5-im", "fcitx5-chinese-addons", "fcitx5-pinyin-zhwiki",
    "noto-fonts", "noto-fonts-cjk", "noto-fonts-emoji", "noto-fonts-extra",
    "ttf-jetbrains-mono-nerd", "ttf-noto-nerd", "man-db", "man-pages",
    "man-pages-zh_cn", "firefox", "kitty", "gst-libav", "gst-plugin-pipewire",
    "gst-plugin-va", "gst-plugins-bad", "gst-plugins-base", "gst-plugins-good",
    "gst-plugins-ugly", "gstreamer", "mesa", "vulkan-radeon",
    "vulkan-icd-loader", "vulkan-tools", "libva-utils", "zip",
  },
  user = {
    "fish", "neovim", "yazi", "fastfetch", "nvtop", "wget", "lazygit",
    "direnv", "tree-sitter-cli", "zed", "ark", "plasma-browser-integration",
    "plasma-systemmonitor", "pacman-contrib", "lostfiles", "nix", "gamemode",
    "steam", "winetricks",
  },
  optional = {
    "btrfs-assistant", "gwenview", "krita", "obs-studio", "samba",
  },
  virt = {
    "dnsmasq", "openbsd-netcat", "qemu-desktop", "swtpm", "virt-manager",
    "docker", "docker-compose",
    extra = { "freerdp", "krdc" },
  },
  rocm = {
    "ollama-rocm", "rocm-hip-sdk", "rocm-smi-lib", "rocminfo",
  },
}
