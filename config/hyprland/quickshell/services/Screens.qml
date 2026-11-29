pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

Singleton {
    // Where pop-ups opened from the keyboard go
    readonly property ShellScreen focused: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
                                           ?? Quickshell.screens[0]

    // The one in front of you, for notifications and the on-screen display: the middle external
    // monitor, the left one of two, or the laptop's own. Left to right as hypr/monitors.lua
    // places them, so each desk's monitors need their positions there.
    readonly property ShellScreen primary: {
        const external = Quickshell.screens.filter(s => !/^(eDP|LVDS|DSI)-/.test(s.name))
                                           .sort((a, b) => a.x - b.x || a.y - b.y);
        return external[Math.floor((external.length - 1) / 2)] ?? Quickshell.screens[0];
    }
}
