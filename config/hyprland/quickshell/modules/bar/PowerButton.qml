import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.services

// A single icon, so no pill (BarPill): it lights up on hover and while the menu is open
Item {
    id: button

    required property ShellScreen screen

    width: Theme.pillSize
    height: Theme.pillSize

    Icon {
        anchors.centerIn: parent
        text: "power_settings_new"
        color: mouse.containsMouse || Menus.isOpen("powermenu", button.screen) ? Theme.accent : Theme.text

        Behavior on color {
            ColorAnimation {
                duration: 100
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        onClicked: Menus.toggle("powermenu", button.screen, false)
    }
}
