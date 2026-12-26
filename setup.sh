#!/usr/bin/env bash
# Run it after archinstall, from the text login, as your normal user:
#   curl -fsSL https://raw.githubusercontent.com/adaspt/dotfiles/main/setup.sh | bash
# After a restart you log in to Hyprland with a terminal and Chrome, and this repo is in
# ~/Projects/personal/dotfiles. 1-desktop.sh adds the Quickshell desktop, and the other scripts
# the rest. Safe to run again any time.
set -euo pipefail

REPO_DIR="$HOME/Projects/personal/dotfiles"

# Inside main, so bash reads the whole script from the pipe before running any of it
main() {
    if [[ $EUID -eq 0 ]]; then
        echo "Run this as your normal user, not root." >&2
        exit 1
    fi

    # Over HTTPS, as there's no SSH key yet
    [[ -d "$REPO_DIR/.git" ]] || git clone https://github.com/adaspt/dotfiles.git "$REPO_DIR"

    # Before the update, so the update is the first thing snapshotted
    setup_snapper
    install_packages
    install_paru_and_chrome
    link_hyprland_config
    setup_graphics
    # After all that the desktop needs, so if any of it fails, the PC still boots to the text login
    setup_login_screen
    link_dotfiles
    link_agent_instructions
    setup_ssh_agent
    setup_linger
    setup_maintenance
    setup_mouse
    setup_battery

    echo
    echo "Done. Restart and log in. SUPER+Return opens a terminal, SUPER+SHIFT+Return Chrome."
    echo "SUPER+SHIFT+Escape logs out."
}

# snap-pac snapshots nothing without this config
setup_snapper() {
    echo "==> Setting up Snapper snapshots of /"
    [[ -f /etc/snapper/configs/root ]] || sudo snapper -c root create-config /
    sudo systemctl enable --now snapper-cleanup.timer
}

install_packages() {
    echo "==> Updating the system and installing Hyprland, the login screen and command-line tools"
    local packages=(
        greetd greetd-tuigreet
        gnome-keyring
        hyprland
        xdg-desktop-portal-hyprland  # screen sharing; only an optional dependency of hyprland
        xdg-desktop-portal-gtk       # file chooser, which the Hyprland portal lacks
        hyprpolkitagent              # asks for the admin password
        hyprlock hypridle
        brightnessctl playerctl      # brightness and media keys
        rtkit                        # realtime priority, so PipeWire audio doesn't crackle under load
        tmux eza fzf zoxide yazi
        less bat btop htop fd ripgrep jq rsync lazygit 7zip
    )
    sudo pacman -Syu --needed --noconfirm "${packages[@]}"
}

install_paru_and_chrome() {
    echo "==> Installing paru and Chrome"
    if ! command -v paru >/dev/null; then
        local build_dir
        build_dir=$(mktemp -d)
        git clone https://aur.archlinux.org/paru-bin.git "$build_dir"
        (cd "$build_dir" && makepkg -si --noconfirm)
        rm -rf "$build_dir"
    fi
    paru -S --needed --noconfirm --skipreview google-chrome
}

# The whole folder, so new files show up without running this again
link_hyprland_config() {
    echo "==> Linking the Hyprland config"
    mkdir -p "$HOME/.config"
    ln -sfnT "$REPO_DIR/config/hyprland/hypr" "$HOME/.config/hypr"
}

setup_graphics() {
    # The ThinkPad first: it has an NVIDIA GPU too
    if [[ $(cat /sys/class/dmi/id/product_name) == 21HF* ]]; then
        setup_thinkpad_graphics
    elif gpu_id 0x10de >/dev/null; then
        setup_nvidia_graphics
    fi
}

# ThinkPad P14s Gen 4 (machine type 21HF): switches off its defective NVIDIA RTX A500, and uses the
# xe driver for the Intel GPU, as i915 caused problems
setup_thinkpad_graphics() {
    echo "==> ThinkPad: switching off the NVIDIA GPU"
    local file
    for file in etc/udev/rules.d/00-remove-nvidia.rules etc/modprobe.d/blacklist-nvidia.conf; do
        sudo install -Dm644 "$REPO_DIR/config/lenovo/$file" "/$file"
    done

    # xe takes a GPU older than Lunar Lake only when forced, and i915 has to let go of it.
    # Back to i915: sudo rm /etc/cmdline.d/xe.conf && sudo mkinitcpio -P
    echo "==> ThinkPad: switching the Intel GPU to the xe driver"
    local id
    id=$(gpu_id 0x8086) || { echo "No Intel GPU found." >&2; exit 1; }
    sudo mkdir -p /etc/cmdline.d
    echo "i915.force_probe=!$id xe.force_probe=$id" | sudo tee /etc/cmdline.d/xe.conf >/dev/null

    # The boot image holds both the blacklist and the kernel arguments
    sudo mkinitcpio -P
}

# Any other PC with an NVIDIA GPU. nvidia-open supports GTX 16xx, RTX 20xx and newer
setup_nvidia_graphics() {
    echo "==> Installing the NVIDIA driver"
    # libva-nvidia-driver decodes video in browsers
    sudo pacman -S --needed --noconfirm nvidia-open nvidia-utils libva-nvidia-driver

    # Keep video memory through suspend
    sudo systemctl enable nvidia-suspend.service nvidia-hibernate.service nvidia-resume.service

    # The Arch wiki's advice: without the kms hook, nouveau stays out of the boot image
    if grep -qE '^HOOKS=.*\bkms\b' /etc/mkinitcpio.conf; then
        sudo sed -i -E '/^HOOKS=/ s/ kms\b//' /etc/mkinitcpio.conf
        sudo mkinitcpio -P
    fi
}

# Not --now, which would end this session. --force replaces another login screen, like GDM
setup_login_screen() {
    echo "==> Setting up the login screen"
    sudo install -Dm644 "$REPO_DIR/config/etc/greetd/config.toml" /etc/greetd/config.toml
    sudo install -Dm644 "$REPO_DIR/config/etc/pam.d/greetd" /etc/pam.d/greetd
    sudo systemctl enable --force greetd
}

# File by file, so folders like ~/.claude keep their other files. Replaces files already there.
# 2-shell.sh links the zsh files
link_dotfiles() {
    echo "==> Linking config/home into ~"
    local file target
    while IFS= read -r -d '' file; do
        target="$HOME/${file#"$REPO_DIR/config/home/"}"
        mkdir -p "$(dirname "$target")"
        ln -sfn "$file" "$target"
    done < <(find "$REPO_DIR/config/home" -type f ! -name .zshrc ! -name .p10k.zsh -print0)
}

# One file for every coding agent, under the name each one reads
link_agent_instructions() {
    echo "==> Linking ~/.agents/AGENTS.md for Claude Code and Codex"
    mkdir -p "$HOME/.claude" "$HOME/.codex"
    ln -sfn "$HOME/.agents/AGENTS.md" "$HOME/.claude/CLAUDE.md"
    ln -sfn "$HOME/.agents/AGENTS.md" "$HOME/.codex/AGENTS.md"
}

# Saves key passphrases in the keyring. Hyprland's env.lua and .zshrc point SSH to it
setup_ssh_agent() {
    echo "==> Enabling the SSH agent"
    systemctl --user enable --now gcr-ssh-agent.socket
}

# Keeps tmux sessions running after you log out
setup_linger() {
    echo "==> Enabling linger"
    sudo loginctl enable-linger "$USER"
}

# Deletes old packages from pacman's cache weekly, keeping the last 3 versions of each.
# fwupd updates firmware, by hand: fwupdmgr refresh && fwupdmgr update
setup_maintenance() {
    echo "==> Setting up package cache cleanup and fwupd"
    sudo pacman -S --needed --noconfirm pacman-contrib fwupd
    sudo systemctl enable --now paccache.timer
}

# MX Master thumb button as Super. Does nothing without that mouse
setup_mouse() {
    echo "==> Mapping the MX Master thumb button to Super"
    sudo install -Dm644 "$REPO_DIR/config/etc/udev/hwdb.d/90-mx-master-thumb.hwdb" \
        /etc/udev/hwdb.d/90-mx-master-thumb.hwdb
    sudo systemd-hwdb update  # compiles hwdb.d for udev
    sudo udevadm trigger --subsystem-match=input --sysname-match='event*'
}

# Stops charging at 80%, where UPower can: on the ThinkPad. UPower remembers it.
# The Framework's limit is in its BIOS
setup_battery() {
    local battery device=org.freedesktop.UPower.Device
    for battery in $(upower -e | grep /battery_); do
        [[ $(busctl get-property org.freedesktop.UPower "$battery" $device ChargeThresholdSupported) == "b true" ]] || continue
        echo "==> Limiting battery charge to 80%"
        sudo busctl call org.freedesktop.UPower "$battery" $device EnableChargeThreshold b true
    done
}

# gpu_id VENDOR: prints the PCI device ID of that vendor's first GPU, like a7a0. Fails if there's none
gpu_id() {
    local dev id
    for dev in /sys/bus/pci/devices/*; do
        if [[ $(<"$dev/vendor") == "$1" && $(<"$dev/class") == 0x03* ]]; then
            id=$(<"$dev/device")
            echo "${id#0x}"
            return
        fi
    done
    return 1
}

# Piped from curl, stdin is this script, so main gets the terminal instead
main "$@" < /dev/tty
