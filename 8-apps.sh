#!/usr/bin/env bash
# Everyday apps: images, videos, torrents, a text editor and a calculator. Run it after setup.sh.
# Safe to run again any time.
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root." >&2
    exit 1
fi

echo "==> Installing apps"
packages=(
    loupe mpv qbittorrent gnome-text-editor gnome-calculator
    qt6-wayland  # qBittorrent native on Wayland, not blurry through XWayland
    xdg-utils    # xdg-mime below
)
sudo pacman -Syu --needed --noconfirm "${packages[@]}"

# Every type each app lists, so images don't open in Chrome
echo "==> Setting Loupe for images, mpv for video and audio, Text Editor for text"
mkdir -p "$HOME/.config"  # without it, xdg-mime saves nothing and says nothing
for desktop in org.gnome.Loupe.desktop mpv.desktop org.gnome.TextEditor.desktop; do
    IFS=';' read -ra mimes < <(sed -n 's/^MimeType=//p' "/usr/share/applications/$desktop")
    xdg-mime default "$desktop" "${mimes[@]}"
done

echo
echo "Done."
