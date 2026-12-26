#!/usr/bin/env bash
# NetBird VPN. Run it from a terminal in Hyprland, after setup.sh: signing in needs a browser.
# Safe to run again any time.
set -euo pipefail

die() { echo "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Run this as your normal user, not root."
[[ -n ${WAYLAND_DISPLAY:-} ]] || die "Run this from a terminal in Hyprland, not from a text login or over SSH."

echo "==> Installing NetBird"
sudo pacman -Syu --noconfirm
paru -S --needed --noconfirm --skipreview netbird-bin
sudo systemctl enable --now netbird@main

# The service takes a moment to start
for _ in {1..15}; do
    if netbird status &>/dev/null; then break; fi
    sleep 1
done
status=$(netbird status --detail) || die "The NetBird service isn't running: journalctl -b -u netbird@main"

if [[ $status != *"Management: Connected"* ]]; then
    read -rp "Control server, like vpn.example.com: " server
    [[ -n $server ]] || die "No control server given."
    [[ $server == *://* ]] || server="https://$server"

    echo "==> Signing in to $server"
    # Only the profile's owner can change its server, and a new install may have no owner yet
    sudo netbird profile claim default
    netbird up --management-url "$server"
fi

echo
echo "Done. NetBird connects by itself from now on. When the sign-in expires: netbird up"
