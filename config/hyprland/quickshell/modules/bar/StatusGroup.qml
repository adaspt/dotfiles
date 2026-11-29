import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.modules.quicksettings
import qs.services

// Network, volume and battery as one button, like GNOME's, for the quick settings panel
Rectangle {
    id: group

    required property ShellScreen screen
    readonly property bool open: QuickSettings.open && QuickSettings.screen === screen
    readonly property int padding: 8

    implicitWidth: icons.implicitWidth + 2 * padding
    implicitHeight: Theme.pillSize
    radius: Theme.radius / 2
    color: hover.hovered || open ? Theme.border : "transparent" // an inactive workspace pill's

    Behavior on color {
        ColorAnimation {
            duration: 100
        }
    }

    HoverHandler {
        id: hover
    }

    MouseArea {
        anchors.fill: parent
        onClicked: QuickSettings.toggle(group.screen, false)
    }

    Row {
        id: icons

        anchors.centerIn: parent
        spacing: 10

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            text: NetworkStatus.icon
        }

        // After the network, like GNOME; dimmed until connected
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: Vpn.active
            opacity: Vpn.connected ? 1 : 0.5
            text: "vpn_key"
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: Audio.available
            text: Audio.icon
        }

        BatteryIndicator {
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
