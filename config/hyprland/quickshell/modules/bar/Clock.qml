import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.services

// The date and time, a button for the Today panel, with a dot for unread notifications
BarPill {
    id: button

    required property ShellScreen screen

    open: Menus.isOpen("today", screen)
    onClicked: Menus.toggle("today", screen, false)
    spacing: 5

    // As wide as the dot, so the time stays centred, like GNOME's
    Item {
        visible: Notifications.unread
        width: dot.width
        height: dot.height
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: Qt.formatDateTime(clock.date, "ddd d MMM  HH:mm")
    }

    Rectangle {
        id: dot

        anchors.verticalCenter: parent.verticalCenter
        visible: Notifications.unread
        width: 6
        height: 6
        radius: 3
        color: Theme.accent
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }
}
