import Quickshell
import QtQuick
import qs.components
import qs.services

// The date and time, a button for the Today panel
BarPill {
    id: button

    required property ShellScreen screen

    open: Menus.isOpen("today", screen)
    onClicked: Menus.toggle("today", screen, false)

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: Qt.formatDateTime(clock.date, "ddd d MMM  HH:mm")
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }
}
