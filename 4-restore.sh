#!/usr/bin/env bash
# SSH keys, VPN and fonts from OneDrive's Backup folder. Run it after 3-onedrive.sh.
# Safe to run again any time.
set -euo pipefail

BACKUP="$HOME/OneDrive/Backup"

die() { echo "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Run this as your normal user, not root."
[[ -f "$BACKUP/secrets.tar.gz.age" ]] || die "$BACKUP/secrets.tar.gz.age not found. Run 3-onedrive.sh first."

# Decrypted secrets: on a tmpfs only this user can read, deleted on exit
SECRETS_DIR=$(mktemp -d -p "$XDG_RUNTIME_DIR" dotfiles-secrets.XXXXXX)
trap 'rm -rf "$SECRETS_DIR"' EXIT

main() {
    restore_ssh
    restore_vpn
    restore_fonts

    echo
    echo "Done."
}

restore_ssh() {
    mkdir -p "$HOME/.ssh"
    if [[ ! -f "$HOME/.ssh/id_ed25519" ]]; then
        sudo pacman -Syu --needed --noconfirm age
        echo "==> Copying SSH keys and config: enter the passphrase of the secrets archive"
        age --decrypt "$BACKUP/secrets.tar.gz.age" | tar -xz -C "$SECRETS_DIR"
        cp -r "$SECRETS_DIR/ssh/." "$HOME/.ssh/"
    fi
    chmod -R go-rwx "$HOME/.ssh"
}

# Each PC has its own WireGuard key, in Backup/agersi-<computer name>.conf
restore_vpn() {
    if nmcli connection show agersi-wg &>/dev/null; then return; fi

    local name config
    name=$(hostnamectl hostname)
    config="$BACKUP/agersi-$name.conf"

    # Two PCs with the same key knock each other off the VPN
    if [[ $name == adas-framework && $(</sys/class/dmi/id/sys_vendor) != Framework ]]; then
        echo "Skipping the VPN: this PC still has the name every install gets, adas-framework."
        echo "Rename it, like: sudo hostnamectl set-hostname adas-desktop. Then run this again."
        return
    fi
    if [[ ! -f "$config" ]]; then
        echo "Skipping the VPN: there's no $config"
        return
    fi

    # NetworkManager names the connection after the file
    echo "==> Importing the WireGuard VPN"
    cp "$config" "$SECRETS_DIR/agersi-wg.conf"
    nmcli connection import type wireguard file "$SECRETS_DIR/agersi-wg.conf"
    # Not connected automatically: nmcli connection up agersi-wg
    nmcli connection modify agersi-wg connection.autoconnect no
    nmcli connection down agersi-wg || true
}

restore_fonts() {
    [[ -d "$BACKUP/fonts" ]] || return 0
    echo "==> Copying fonts"
    mkdir -p "$HOME/.local/share/fonts"
    cp -r "$BACKUP/fonts/." "$HOME/.local/share/fonts/"
    fc-cache -f
}

main
