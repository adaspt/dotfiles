import QtQuick
import qs.components
import qs.config
import qs.services

Menu {
    id: root

    name: "quicksettings" // SUPER+S
    panelWidth: 360
    inset: 16

    // The first control, each time it opens
    onOpened: content.nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)

    // "2 h 10 min", "45 min"
    function duration(seconds: real): string {
        const minutes = Math.round(seconds / 60);
        const hours = Math.floor(minutes / 60);
        return hours > 0 ? `${hours} h ${minutes % 60} min` : `${minutes} min`;
    }

    readonly property string batteryText: Battery.full ? "Fully charged"
        : Battery.notCharging ? "Plugged in, not charging"
        : Battery.charging ? (Battery.timeToFull > 0 ? `Charging, full in ${duration(Battery.timeToFull)}` : "Charging")
        : Battery.timeToEmpty > 0 ? `${duration(Battery.timeToEmpty)} left`
        : ""

    Column {
        id: content

        width: parent.width
        spacing: 14

        Row {
            visible: Battery.available
            spacing: 8

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                text: Battery.icon
                font.pixelSize: 20
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: Battery.percent + "%"
                font.pointSize: 11
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                visible: text !== ""
                text: "· " + root.batteryText
                color: Qt.alpha(Theme.text, 0.7)
                font.pointSize: 11
                font.weight: Font.Normal
            }
        }

        Grid {
            width: parent.width
            columns: 2
            spacing: 8

            Tile {
                visible: Vpn.available
                icon: Vpn.active ? "vpn_key" : "vpn_key_off"
                title: "VPN"
                subtitle: Vpn.failed ? "Couldn't connect"
                        : Vpn.state === "activating" ? "Connecting…"
                        : Vpn.state === "deactivating" ? "Disconnecting…"
                        : Vpn.name
                checked: Vpn.active
                onClicked: Vpn.toggle()
            }

            Tile {
                icon: DoNotDisturb.active ? "notifications_off" : "notifications"
                title: "Do Not Disturb"
                subtitle: DoNotDisturb.active && !DoNotDisturb.manual ? "While sharing" : ""
                checked: DoNotDisturb.active
                onClicked: DoNotDisturb.toggle()
            }
        }

        // The sliders last: the least used

        Row {
            width: parent.width
            spacing: 12

            IconButton {
                id: muteButton

                anchors.verticalCenter: parent.verticalCenter
                icon: Audio.icon
                onClicked: Audio.toggleMute()
            }

            StyledSlider {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - muteButton.width - parent.spacing
                enabled: Audio.available
                level: Math.min(Audio.volume, 1)
                onMoved: Audio.setVolume(value)
            }
        }

        Row {
            visible: Brightness.available
            width: parent.width
            spacing: 12

            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: muteButton.width
                height: muteButton.height

                Icon {
                    anchors.centerIn: parent
                    text: Brightness.icon
                    font.pixelSize: 20
                }
            }

            StyledSlider {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - muteButton.width - parent.spacing
                level: Brightness.level
                onMoved: Brightness.setLevel(value)
            }
        }
    }
}
