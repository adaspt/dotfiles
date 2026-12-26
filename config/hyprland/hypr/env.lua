-- The same as cursor-size in config/gnome.ini, which GTK apps use
hl.env("XCURSOR_SIZE", "32")
hl.env("HYPRCURSOR_SIZE", "32")

-- gcr-ssh-agent, enabled by setup.sh. Hyprland doesn't get the systemd user environment, where gcr
-- sets this
hl.env("SSH_AUTH_SOCK", os.getenv("XDG_RUNTIME_DIR") .. "/gcr/ssh")
