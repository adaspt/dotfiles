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

    # snap-pac snapshots nothing without this config. Before the update, so the update is the
    # first thing snapshotted
    echo "==> Setting up Snapper snapshots of /"
    [[ -f /etc/snapper/configs/root ]] || sudo snapper -c root create-config /
    sudo systemctl enable --now snapper-cleanup.timer

    echo "==> Updating the system and installing Hyprland and the login screen"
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
    )
    sudo pacman -Syu --needed --noconfirm "${packages[@]}"

    echo "==> Installing paru and Chrome"
    if ! command -v paru >/dev/null; then
        local build_dir
        build_dir=$(mktemp -d)
        git clone https://aur.archlinux.org/paru-bin.git "$build_dir"
        (cd "$build_dir" && makepkg -si --noconfirm)
        rm -rf "$build_dir"
    fi
    paru -S --needed --noconfirm --skipreview google-chrome

    # The whole folder, so new files show up without running this again
    echo "==> Linking the Hyprland config"
    mkdir -p "$HOME/.config"
    ln -sfnT "$REPO_DIR/config/hyprland/hypr" "$HOME/.config/hypr"

    # The ThinkPad first: it has an NVIDIA GPU too
    if [[ $(cat /sys/class/dmi/id/product_name) == 21HF* ]]; then
        setup_thinkpad_name
        setup_thinkpad_graphics
    elif gpu_id 0x10de >/dev/null; then
        setup_nvidia
    fi

    # After all that the desktop needs, so if any of it fails, the PC still boots to the text login.
    # Not --now, which would end this session. --force replaces another login screen, like GDM
    echo "==> Setting up the login screen"
    sudo install -Dm644 "$REPO_DIR/config/etc/greetd/config.toml" /etc/greetd/config.toml
    sudo install -Dm644 "$REPO_DIR/config/etc/pam.d/greetd" /etc/pam.d/greetd
    sudo systemctl enable --force greetd

    setup_maintenance
    setup_mouse
    setup_battery

    echo
    echo "Done. Restart and log in. SUPER+Return opens a terminal, SUPER+SHIFT+Return Chrome."
    echo "SUPER+SHIFT+Escape logs out."
}

# archinstall.json names every PC adas-framework. Here, before Chrome first runs: it won't open a
# profile that was in use under another name. 4-restore.sh picks the VPN key by the name
setup_thinkpad_name() {
    [[ $(hostnamectl hostname) != adas-lenovo ]] || return 0
    echo "==> ThinkPad: naming it adas-lenovo"
    sudo hostnamectl set-hostname adas-lenovo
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
setup_nvidia() {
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
