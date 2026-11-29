import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.config
import qs.services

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

    StyledText {
        anchors.centerIn: parent
        text: Qt.formatDateTime(clock.date, "ddd d MMM  HH:mm")
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Theme.gap // in line with the windows' right edge
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            text: NetworkStatus.icon
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: Audio.available
            text: Audio.icon
        }

        BatteryIndicator {
            anchors.verticalCenter: parent.verticalCenter
        }

        PowerButton {
            anchors.verticalCenter: parent.verticalCenter
            screen: bar.screen
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
