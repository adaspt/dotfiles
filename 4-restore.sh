#!/usr/bin/env bash
# SSH keys and fonts from OneDrive's Backup folder. Run it after 3-onedrive.sh.
# Safe to run again any time.
set -euo pipefail

BACKUP="$HOME/OneDrive/Backup"

die() { echo "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Run this as your normal user, not root."
[[ -f "$BACKUP/ssh.tar.gz.age" ]] || die "$BACKUP/ssh.tar.gz.age not found. Run 3-onedrive.sh first."

main() {
    restore_ssh
    restore_fonts

    echo
    echo "Done."
}

restore_ssh() {
    mkdir -p "$HOME/.ssh"
    if [[ ! -f "$HOME/.ssh/id_ed25519" ]]; then
        sudo pacman -Syu --needed --noconfirm age
        echo "==> Restoring SSH keys, config and known hosts: enter the passphrase of ssh.tar.gz.age"
        age --decrypt "$BACKUP/ssh.tar.gz.age" | tar -xz -C "$HOME/.ssh"
    fi
    chmod -R go-rwx "$HOME/.ssh"
}

restore_fonts() {
    [[ -d "$BACKUP/fonts" ]] || return 0
    echo "==> Copying fonts"
    mkdir -p "$HOME/.local/share/fonts"
    cp -r "$BACKUP/fonts/." "$HOME/.local/share/fonts/"
    fc-cache -f
}

main
