#!/usr/bin/env bash
# The Quickshell desktop for Hyprland, which setup.sh installs. Run it after that. Safe to run again any time.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$REPO_DIR/config/hyprland"

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root." >&2
    exit 1
fi

echo "==> Installing Quickshell and the programs the desktop uses"
packages=(
    quickshell
    inter-font                     # the shell's font (Theme.qml) and hyprlock's
    ttf-material-symbols-variable  # the shell's icons
    grim slurp
    hyprpicker  # freezes the screen while you select a screenshot
    satty
    wl-clipboard  # wl-copy, which satty copies with
    hyprshutdown  # the power menu's log out, reboot and shut down
    libnotify     # notify-send, for the low battery warning
    nautilus      # SUPER+E
    pavucontrol   # choosing the sound output and microphone, volume per app
)
sudo pacman -Syu --needed --noconfirm "${packages[@]}"

# Whole folders, not file by file like config/home, so new files show up without
# running this again
echo "==> Linking the Quickshell and satty configs into ~/.config"
for name in quickshell satty; do
    ln -sfnT "$CONFIG_DIR/$name" "$HOME/.config/$name"
done
# satty's output-filename
mkdir -p "$HOME/Pictures/Screenshots"

# Dark style, among others
echo "==> Applying config/gnome.ini"
dconf load / < "$REPO_DIR/config/gnome.ini"

echo
echo "Done. Log out and back in if this is the first time."
echo "SUPER+Return opens ghostty, SUPER+Space the launcher, SUPER+Escape the power menu."
