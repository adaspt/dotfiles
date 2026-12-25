#!/usr/bin/env bash
# The Quickshell desktop for Hyprland, which setup.sh installs. Run it after that. Safe to run again any time.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$REPO_DIR/config/hyprland"

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root." >&2
    exit 1
fi

echo "==> Installing Quickshell and the screenshot tools"
packages=(
    quickshell
    inter-font                     # the shell's font (Theme.qml) and hyprlock's
    ttf-material-symbols-variable  # the shell's icons
    grim slurp
    hyprpicker  # freezes the screen while you select a screenshot
    satty
    hyprshutdown  # the power menu's log out, reboot and shut down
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

# VS Code picks a keyring by XDG_CURRENT_DESKTOP and doesn't recognise Hyprland,
# so it says "OS keyring couldn't be identified".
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
echo "Done. Log out and back in if this is the first time."
echo "SUPER+Return opens ghostty, SUPER+Space the launcher, SUPER+Escape the power menu."
