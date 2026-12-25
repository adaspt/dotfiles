#!/usr/bin/env bash
# Steam. Run it after setup.sh, which installs the NVIDIA driver. Safe to run again any time.
set -euo pipefail

die() { echo "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Run this as your normal user, not root."

# Steam needs the 32-bit packages in multilib, which Arch ships commented out
if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
    echo "==> Enabling the multilib repo"
    sudo sed -i '/^#\[multilib\]$/,/^#Include/ s/^#//' /etc/pacman.conf
    grep -q '^\[multilib\]' /etc/pacman.conf || die "Couldn't enable multilib in /etc/pacman.conf"
fi

# Steam needs a 64-bit and a 32-bit Vulkan driver. Named, or --noconfirm would pick them, maybe for
# the wrong GPU
drivers=(vulkan-intel lib32-vulkan-intel)
if pacman -Q nvidia-utils &>/dev/null; then drivers=(nvidia-utils lib32-nvidia-utils); fi
echo "==> Installing Steam"
sudo pacman -Syu --needed --noconfirm steam "${drivers[@]}"

echo
echo "Done."
