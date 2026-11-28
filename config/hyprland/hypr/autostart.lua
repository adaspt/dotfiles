-- Started directly, not as systemd user services: GNOME also reaches
-- graphical-session.target, and linger (setup.sh) keeps the user's services
-- running after logout. As children of Hyprland they never run in GNOME.

hl.on("hyprland.start", function()
    hl.exec_cmd("qs")
    hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("mako")
end)
