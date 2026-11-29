import Quickshell
import QtQuick
import qs.components
import qs.services

// Do Not Disturb, network, VPN, volume and battery as one button, like GNOME's, for the quick
// settings panel
BarPill {
    id: group

    required property ShellScreen screen

    open: Menus.isOpen("quicksettings", screen)
    onClicked: Menus.toggle("quicksettings", screen, false)

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        visible: DoNotDisturb.active
        text: "notifications_off"
    }

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        opacity: NetworkStatus.dimmed ? 0.5 : 1 // as the VPN key while connecting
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
