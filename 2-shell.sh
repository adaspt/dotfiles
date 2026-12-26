#!/usr/bin/env bash
# zsh with Powerlevel10k. Run it after setup.sh, which installs the command-line tools .zshrc uses,
# then log out and back in. Safe to run again any time.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root." >&2
    exit 1
fi

echo "==> Installing zsh"
sudo pacman -Syu --needed --noconfirm \
    zsh zsh-autosuggestions zsh-syntax-highlighting zsh-history-substring-search

# Cloned, not the AUR package, which compiles gitstatusd; p10k downloads a prebuilt one
echo "==> Installing Powerlevel10k"
p10k_dir="$HOME/.local/share/powerlevel10k"
if [[ -d "$p10k_dir/.git" ]]; then
    git -C "$p10k_dir" pull --ff-only || echo "Couldn't update $p10k_dir, keeping it as it is."
else
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k_dir"
fi

echo "==> Linking .zshrc and .p10k.zsh into ~"
ln -sfn "$REPO_DIR/config/home/.zshrc" "$HOME/.zshrc"
ln -sfn "$REPO_DIR/config/home/.p10k.zsh" "$HOME/.p10k.zsh"

echo "==> Setting zsh as your shell"
[[ $(getent passwd "$USER" | cut -d: -f7) == /usr/bin/zsh ]] || sudo chsh -s /usr/bin/zsh "$USER"

echo
echo "Done. Log out and back in, so new terminals open zsh."
