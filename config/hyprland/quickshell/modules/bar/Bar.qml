import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.config

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: "transparent"
    WlrLayershell.namespace: "quickshell-bar"

    Workspaces {
        anchors.left: parent.left
        anchors.leftMargin: Theme.gap // in line with the windows' left edge
        anchors.verticalCenter: parent.verticalCenter
        screen: bar.screen
    }

    Clock {
        anchors.centerIn: parent
        screen: bar.screen
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Theme.gap // in line with the windows' right edge
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        InputSource {
            anchors.verticalCenter: parent.verticalCenter
        }

        StatusGroup {
            anchors.verticalCenter: parent.verticalCenter
            screen: bar.screen
        }

        PowerButton {
            anchors.verticalCenter: parent.verticalCenter
            screen: bar.screen
        }
    }
}
