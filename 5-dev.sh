#!/usr/bin/env bash
# Development tools: VS Code, .NET, Azure, Node.js, and Claude Code, Codex and T3 Code.
# Run it after setup.sh, which installs paru. Safe to run again any time.
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root." >&2
    exit 1
fi

echo "==> Installing development packages"
packages=(
    # The ASP.NET packages are separate on Arch; without them, web projects fail with NETSDK1226.
    dotnet-sdk-10.0 aspnet-targeting-pack-10.0 aspnet-runtime-10.0
    azure-cli nvm
    openai-codex
)
sudo pacman -Syu --needed --noconfirm "${packages[@]}"
paru -S --needed --noconfirm --skipreview visual-studio-code-bin azure-functions-core-tools-bin t3code-bin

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

echo "==> Installing the EF Core tools (dotnet ef)"
[[ -x "$HOME/.dotnet/tools/dotnet-ef" ]] || dotnet tool install --global dotnet-ef

# In its own bash: nvm isn't written for set -euo pipefail
echo "==> Installing Node.js 24 with nvm"
mkdir -p "$HOME/.nvm"
bash -c 'source /usr/share/nvm/init-nvm.sh && nvm install 24 && nvm alias default 24'

# The native installer, as it updates itself
echo "==> Installing Claude Code"
[[ -x "$HOME/.local/bin/claude" ]] || curl -fsSL https://claude.ai/install.sh | bash

echo
echo "Done. Open a new terminal to use nvm and dotnet ef."
