import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.modules.powermenu

Item {
    id: button

    required property ShellScreen screen
    readonly property bool open: PowerMenu.open && PowerMenu.screen === screen

    width: Theme.pillSize
    height: Theme.pillSize

    Icon {
        anchors.centerIn: parent
        text: "power_settings_new"
        color: button.open ? Theme.accent : Theme.text
    }

    MouseArea {
        anchors.fill: parent
        onClicked: PowerMenu.toggle(button.screen)
    }
}
