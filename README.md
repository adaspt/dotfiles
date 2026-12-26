# dotfiles

Arch Linux with Hyprland on a Framework laptop, a ThinkPad P14s Gen 4 and a desktop with an NVIDIA
GTX 1660 Super.

- `config/hyprland/`: Hyprland's config, linked to `~/.config/hypr` by `setup.sh`, and its Quickshell
  desktop, linked by `1-desktop.sh`
- `config/gnome.ini`: dark style and other settings for GTK apps, loaded by `1-desktop.sh`
- `config/home/`: linked into `~` by `setup.sh`, and the zsh files by `2-shell.sh`, so editing the
  files in `~` edits the repo. `.agents/AGENTS.md` holds the instructions for both Claude Code and
  Codex
- `config/etc/`: login screen and mouse button files, copied to `/etc` by `setup.sh`

## Install

1. Boot the Arch ISO and connect to Wi-Fi (`iwctl device list` shows the device if it isn't `wlan0`):

   ```sh
   iwctl --passphrase '<password>' station wlan0 connect '<network>'
   ```

2. Run archinstall. Under **Authentication**, add one user as superuser. The install **wipes
   `/dev/nvme0n1`**; check with `lsblk` that it's the right disk. Don't chroot into the new system
   at the end; `poweroff`, remove the USB and turn the PC on.

   ```sh
   archinstall --config-url https://raw.githubusercontent.com/adaspt/dotfiles/main/archinstall.json
   ```

3. Log in on the text console, connect to Wi-Fi and run the setup:

   ```sh
   nmcli --ask device wifi connect '<network>'
   curl -fsSL https://raw.githubusercontent.com/adaspt/dotfiles/main/setup.sh | bash
   ```

   It installs Hyprland, a login screen, command-line tools and Chrome, clones this repo to
   `~/Projects/personal/dotfiles` and links the dotfiles in `config/home`. Restart and log in:
   SUPER+Return opens a terminal, SUPER+SHIFT+Return Chrome, SUPER+Q closes a window and
   SUPER+SHIFT+Escape logs out.

4. Then, from `~/Projects/personal/dotfiles`, the scripts for the parts you want:

   - `./1-desktop.sh`: the Quickshell desktop. Log out and back in afterwards
   - `./2-shell.sh`: zsh with Powerlevel10k. Log out and back in afterwards
   - `./3-onedrive.sh`: OneDrive sync. It asks you to sign in: open the link in Chrome, sign in,
     paste the address of the blank page you land on
   - `./4-restore.sh`: SSH keys, VPN and fonts from OneDrive's `Backup` folder. It asks for the
     passphrase of the secrets archive. The VPN goes by the computer's name, so set that first:
     `sudo hostnamectl set-hostname adas-lenovo`
   - `./5-dev.sh`: VS Code, .NET, Azure CLI, Node.js, Claude Code, Codex and T3 Code
   - `./6-geforcenow.sh`: GeForce NOW
   - `./7-steam.sh`: Steam
   - `./8-apps.sh`: Loupe for images, mpv for video and audio, qBittorrent, Text Editor and
     Calculator
   - `./9-ssh-server.sh`: SSH server that lets in the keys from github.com/adaspt.keys, or the password

All scripts are safe to run again, e.g. after changing the repo.

## Troubleshooting

- **Ctrl+Alt+F3** opens a text login. `journalctl -b -u greetd` shows login screen errors,
  `journalctl --user -b` the session's, and `sudo systemctl disable greetd` boots to text
- Wi-Fi: `nmtui`. Bluetooth: `bluetoothctl`
- OneDrive: `journalctl --user -u onedrive -f`
- Undo an update: `sudo snapper -c root list` lists the snapshots taken on every pacman and paru
  run, `sudo snapper -c root undochange 41..42` undoes one
- Desktop: `nvidia-smi` should show the GTX 1660 SUPER. `journalctl -u sshd` shows SSH logins and
  why they were refused
- ThinkPad: `lspci -k -d 8086::0300` should show `Kernel driver in use: xe`, and `lspci -d 10de:`
  nothing. Back to `i915`: `sudo rm /etc/cmdline.d/xe.conf && sudo mkinitcpio -P`, then restart

## Maintenance

- Firmware updates: `fwupdmgr refresh && fwupdmgr update`
- VPN: `nmcli connection up agersi-wg`; it doesn't connect by itself. Each PC has its own key, in
  `Backup/agersi-<computer name>.conf` in OneDrive
- Secrets archive, `Backup/secrets.tar.gz.age` in OneDrive: `ssh/`, copied into `~/.ssh` (keys
  and `config`). To update it:

  ```sh
  mkdir -p ~/secrets/ssh && cd ~/secrets
  cp ~/.ssh/id_* ~/.ssh/known_hosts ~/.ssh/config ssh/
  tar -czf - ssh | age --passphrase --armor -o ~/OneDrive/Backup/secrets.tar.gz.age
  cd ~ && rm -rf ~/secrets
  ```
