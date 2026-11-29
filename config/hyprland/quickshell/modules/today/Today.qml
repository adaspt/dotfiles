import Quickshell
import QtQuick
import qs.components
import qs.config

// Under the clock, like GNOME's date menu
Menu {
    name: "today" // SUPER+V, GNOME's
    position: "middle"
    panelWidth: 360
    inset: 16

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Column {
        width: parent.width
        spacing: 2

        StyledText {
            text: Qt.formatDate(clock.date, "dddd")
            color: Qt.alpha(Theme.text, 0.7)
            font.weight: Font.Normal
        }

        StyledText {
            text: Qt.formatDate(clock.date, "d MMMM yyyy")
            font.pointSize: 14
        }
    }
}
