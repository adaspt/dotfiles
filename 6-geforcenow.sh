#!/usr/bin/env bash
# GeForce NOW. Run it from a terminal in Hyprland, after setup.sh. Safe to run again any time.
set -euo pipefail

die() { echo "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Run this as your normal user, not root."
[[ -n ${WAYLAND_DISPLAY:-} ]] || die "Run this from a terminal in Hyprland, not from a text login or over SSH."

echo "==> Installing flatpak"
sudo pacman -Syu --needed --noconfirm flatpak

# NVIDIA's installer sets it up as a user flatpak. It writes its log to the working directory,
# so it runs in a temp dir
if ! flatpak info --user com.nvidia.geforcenow &>/dev/null; then
    echo "==> Installing GeForce NOW"
    flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    dir=$(mktemp -d)
    curl -fSL -o "$dir/GeForceNOWSetup.bin" https://international.download.nvidia.com/GFNLinux/GeForceNOWSetup.bin
    chmod +x "$dir/GeForceNOWSetup.bin"
    (cd "$dir" && ./GeForceNOWSetup.bin) || die "GeForce NOW install failed, see $dir/GeForceNOWSetup.log"
    rm -rf "$dir"
fi

echo
echo "Done. If the launcher doesn't show GeForce NOW, log out and back in."
