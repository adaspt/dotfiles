pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

Singleton {
    // Where pop-ups opened from the keyboard go, and the on-screen display and notifications
    readonly property ShellScreen focused: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
                                           ?? Quickshell.screens[0]
}
