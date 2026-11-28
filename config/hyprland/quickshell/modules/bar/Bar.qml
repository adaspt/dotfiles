import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components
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
    implicitHeight: 30 // 6px above and below the 18px pills, like the gaps around windows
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

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
