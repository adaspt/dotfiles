pragma Singleton

import Quickshell
import QtQuick

// Nord: https://www.nordtheme.com/docs/colors-and-palettes
Singleton {
    // Colours with alpha are #AARRGGBB in QML, not #RRGGBBAA as in fuzzel and mako
    readonly property color bg: "#2e3440"              // nord0
    readonly property color bgTranslucent: "#e02e3440" // nord0 at 88%, blurred behind (hypr/rules.lua)
    readonly property color border: "#4c566a"          // nord3
    readonly property color text: "#d8dee9"            // nord4
    readonly property color textBright: "#eceff4"      // nord6
    readonly property color accent: "#88c0d0"          // nord8
    readonly property color urgent: "#bf616a"          // nord11

    readonly property string font: "Inter"
    readonly property real fontSize: 11

    readonly property int radius: 10 // Hyprland's rounding
    readonly property int gap: 6     // Hyprland's gaps_out

    // Copied there by setup.sh; GNOME and hyprlock use the same one
    readonly property string wallpaper: "file://" + Quickshell.env("HOME") + "/Pictures/Wallpapers/arch-01.png"
}
