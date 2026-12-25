#!/usr/bin/env bash
# SSH server, for logging in to this PC from others. Run it after setup.sh. Safe to run again any time.
# Your GitHub keys log in without a password; phones and tablets can use the password.
set -euo pipefail

KEYS_URL=https://github.com/adaspt.keys
AUTHORIZED="$HOME/.ssh/authorized_keys"

die() { echo "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Run this as your normal user, not root."

echo "==> Installing OpenSSH"
sudo pacman -Syu --needed --noconfirm openssh

# Adds only, so keys you added by hand, or have since removed from GitHub, stay
echo "==> Allowing the keys from $KEYS_URL"
keys=$(curl -fsSL "$KEYS_URL") || die "Couldn't download $KEYS_URL"
[[ $keys == ssh-* ]] || die "No keys at $KEYS_URL"
mkdir -p "$HOME/.ssh"
touch "$AUTHORIZED"
while read -r key; do
    grep -qF "$key" "$AUTHORIZED" || echo "$key adaspt@github" >> "$AUTHORIZED"
done <<< "$keys"
chmod 700 "$HOME/.ssh"
chmod 600 "$AUTHORIZED"

# firewalld's default zone lets SSH in
echo "==> Starting the SSH server"
sudo systemctl enable --now sshd

echo
echo "Done. From another PC: ssh $USER@$(ip -4 route get 1.1.1.1 | sed -n 's/.* src \([^ ]*\).*/\1/p')"
