import Quickshell
import Quickshell.Hyprland
import QtQuick
import qs.components
import qs.config

Row {
    id: root

    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)

    spacing: 4

    Repeater {
        model: Hyprland.workspaces

        Rectangle {
            id: pill

            required property HyprlandWorkspace modelData

            // Special workspaces (the scratchpad) have negative ids
            visible: modelData.id > 0 && modelData.monitor === root.monitor
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(height, label.implicitWidth + 8) // wider only for a named workspace
            height: Theme.pillSize
            radius: Theme.radius / 2
            color: modelData.urgent ? Theme.urgent
                 : modelData.active ? Theme.accent
                 : Theme.border

            StyledText {
                id: label

                anchors.centerIn: parent
                text: pill.modelData.name
                color: pill.modelData.active || pill.modelData.urgent ? Theme.bg : Theme.text
            }

            MouseArea {
                anchors.fill: parent
                onClicked: pill.modelData.activate()
            }
        }
    }
}
