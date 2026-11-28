#!/usr/bin/env bash
# Hyprland with a Quickshell shell, next to GNOME: pick it on the login screen.
# Run it after setup.sh. Safe to run again any time.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$REPO_DIR/config/hyprland"

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root." >&2
    exit 1
fi

echo "==> Installing Hyprland and Quickshell"
packages=(
    hyprland
    xdg-desktop-portal-hyprland  # screen sharing; only an optional dependency of hyprland
    xdg-desktop-portal-gtk       # file chooser, which the Hyprland portal lacks
    hyprpolkitagent
    hyprlock hypridle
    quickshell
    inter-font                     # the shell's font (Theme.qml)
    ttf-material-symbols-variable  # the shell's icons
    brightnessctl
    grim slurp
    hyprpicker  # freezes the screen while you select a screenshot
    satty
    playerctl
    hyprshutdown

    # Until Quickshell has its own
    fuzzel
    mako  # remove it along with adding Quickshell's: both want org.freedesktop.Notifications
)
sudo pacman -Syu --needed --noconfirm "${packages[@]}"

# Whole folders, not file by file like config/home, so new files show up without
# running this again
echo "==> Linking config/hyprland into ~/.config"
for name in hypr quickshell fuzzel mako satty; do
    ln -sfnT "$CONFIG_DIR/$name" "$HOME/.config/$name"
done
# satty's output-filename
mkdir -p "$HOME/Pictures/Screenshots"

# VS Code picks a keyring by XDG_CURRENT_DESKTOP and doesn't recognise Hyprland,
# so it says "OS keyring couldn't be identified". GNOME uses gnome-libsecret anyway.
# argv.json isn't linked from the repo: VS Code keeps a per-machine crash-reporter-id
# in it. It's JSON with comments, so it's edited with sed.
argv="$HOME/.vscode/argv.json"
setting='"password-store": "gnome-libsecret"'
if command -v code >/dev/null && ! grep -qs '"password-store"' "$argv"; then
    echo "==> Pointing VS Code at gnome-keyring"
    mkdir -p "$(dirname "$argv")"
    if grep -qs '^[[:space:]]*"' "$argv"; then
        # As the first property: the comma is safe because others follow
        sed -i "0,/{/s//{\n\t$setting,/" "$argv"
    else
        # Missing, or no properties yet
        printf '{\n\t%s\n}\n' "$setting" > "$argv"
    fi
elif grep -qs '"password-store"' "$argv" &&
    ! grep -qE '"password-store"[[:space:]]*:[[:space:]]*"gnome-libsecret"' "$argv"; then
    echo "Warning: $argv sets a different password-store, leaving it alone." >&2
fi

echo
echo "Done. Log out and pick Hyprland from the gear on the login screen."
echo "SUPER+Return opens ghostty, SUPER+Space the launcher, SUPER+Escape the power menu."
