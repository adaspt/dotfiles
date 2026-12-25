#!/usr/bin/env bash
# OneDrive sync. Run it from a terminal in Hyprland, after setup.sh: signing in needs a browser.
# Safe to run again any time.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config/onedrive"

die() { echo "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Run this as your normal user, not root."
[[ -n ${WAYLAND_DISPLAY:-} ]] || die "Run this from a terminal in Hyprland, not from a text login or over SSH."

echo "==> Installing the OneDrive client"
sudo pacman -Syu --noconfirm
paru -S --needed --noconfirm --skipreview onedrive-abraunegg

# Copied, not linked: after a change to these, the client refuses to sync until --resync
mkdir -p "$CONFIG_DIR"
for file in config sync_list; do
    [[ -f "$CONFIG_DIR/$file" ]] || cp "$REPO_DIR/config/onedrive/$file" "$CONFIG_DIR/$file"
done

if ! systemctl --user is-enabled --quiet onedrive; then
    if [[ ! -f "$CONFIG_DIR/refresh_token" ]]; then
        echo "==> Signing in to OneDrive"
        echo "Open the link below in Chrome, sign in, then paste the address of the blank page you land on."
        onedrive || true  # exits non-zero, as it wasn't told to sync
        [[ -f "$CONFIG_DIR/refresh_token" ]] || die "OneDrive sign-in failed."
    fi

    # Backup/ now, so 4-restore.sh can use it right away; the service syncs the rest.
    # --resync, as a first sync with a sync_list has no saved state yet
    echo "==> Syncing OneDrive Backup/"
    onedrive --sync --single-directory Backup --resync --resync-auth
    systemctl --user enable --now onedrive
fi

echo
echo "Done. OneDrive keeps syncing in the background: journalctl --user -u onedrive -f"
