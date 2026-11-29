pragma Singleton

import Quickshell
import QtQuick

// Nord: https://www.nordtheme.com/docs/colors-and-palettes
Singleton {
    readonly property color bg: "#2e3440"         // nord0
    readonly property color border: "#4c566a"     // nord3
    readonly property color text: "#d8dee9"       // nord4
    readonly property color accent: "#88c0d0"     // nord8
    readonly property color warning: "#ebcb8b"    // nord13
    readonly property color urgent: "#bf616a"     // nord11
    // Pop-ups: menus and notifications. fuzzel.ini and hyprlock.conf use the same (d9)
    readonly property color surface: Qt.alpha(bg, 0.85)

    readonly property string font: "Inter"
    readonly property string iconFont: "Material Symbols Rounded"
    readonly property real fontSize: 10
    readonly property int fontWeight: Font.DemiBold

    readonly property int radius: 10 // Hyprland's rounding
    readonly property int gap: 6     // Hyprland's side gaps_out
    readonly property int pillSize: 18
    readonly property int barHeight: pillSize + 2 * gap // the same gap around the pills as around windows

    // Copied there by setup.sh; GNOME and hyprlock use the same one
    readonly property string wallpaper: "file://" + Quickshell.env("HOME") + "/Pictures/Wallpapers/arch-01.png"
}
