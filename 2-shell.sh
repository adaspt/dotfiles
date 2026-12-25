#!/usr/bin/env bash
# zsh with Powerlevel10k, command-line tools and the dotfiles in config/home. Run it after setup.sh,
# then log out and back in. Safe to run again any time.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root." >&2
    exit 1
fi

echo "==> Installing zsh and command-line tools"
packages=(
    zsh zsh-autosuggestions zsh-syntax-highlighting zsh-history-substring-search
    tmux eza fzf zoxide yazi
    less bat btop htop fd ripgrep jq rsync lazygit 7zip
)
sudo pacman -Syu --needed --noconfirm "${packages[@]}"

# Cloned, not the AUR package, which compiles gitstatusd; p10k downloads a prebuilt one
echo "==> Installing Powerlevel10k"
p10k_dir="$HOME/.local/share/powerlevel10k"
if [[ -d "$p10k_dir/.git" ]]; then
    git -C "$p10k_dir" pull --ff-only || echo "Couldn't update $p10k_dir, keeping it as it is."
else
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k_dir"
fi

# File by file, so folders like ~/.claude keep their other files. Replaces files already there
echo "==> Linking config/home into ~"
while IFS= read -r -d '' file; do
    target="$HOME/${file#"$REPO_DIR/config/home/"}"
    mkdir -p "$(dirname "$target")"
    ln -sfn "$file" "$target"
done < <(find "$REPO_DIR/config/home" -type f -print0)

# One file for every coding agent, under the name each one reads
echo "==> Linking ~/.agents/AGENTS.md for Claude Code and Codex"
mkdir -p "$HOME/.claude" "$HOME/.codex"
ln -sfn "$HOME/.agents/AGENTS.md" "$HOME/.claude/CLAUDE.md"
ln -sfn "$HOME/.agents/AGENTS.md" "$HOME/.codex/AGENTS.md"

# The SSH agent .zshrc points to: it saves key passphrases in the keyring
echo "==> Enabling the SSH agent"
systemctl --user enable --now gcr-ssh-agent.socket

# Linger keeps tmux sessions running after you log out
echo "==> Setting zsh as your shell and enabling linger"
[[ $(getent passwd "$USER" | cut -d: -f7) == /usr/bin/zsh ]] || sudo chsh -s /usr/bin/zsh "$USER"
sudo loginctl enable-linger "$USER"

echo
echo "Done. Log out and back in, so new terminals open zsh."
