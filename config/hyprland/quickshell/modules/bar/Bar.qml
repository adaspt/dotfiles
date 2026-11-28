import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.config

PanelWindow {
    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: Theme.gap
        left: Theme.gap
        right: Theme.gap
    }
    implicitHeight: 32
    color: "transparent"
    WlrLayershell.namespace: "quickshell-bar"

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.bgTranslucent
        border.width: 1
        border.color: Theme.border

        Text {
            anchors.centerIn: parent
            text: Qt.formatDateTime(clock.date, "ddd d MMM  HH:mm")
            color: Theme.text
            font.family: Theme.font
            font.pointSize: Theme.fontSize
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
