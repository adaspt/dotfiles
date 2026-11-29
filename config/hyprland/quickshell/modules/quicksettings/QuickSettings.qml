pragma Singleton

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.config
import qs.services

Singleton {
    id: root

    readonly property bool open: Menus.current === "quicksettings"
    property ShellScreen screen: Quickshell.screens[0]
    // Focus rings only while using the keyboard: opened with SUPER+S, or after a key press
    property bool keyboard: false

    function toggle(screen: ShellScreen, byKeyboard: bool): void {
        if (!open) {
            root.screen = screen;
            keyboard = byKeyboard;
        }
        Menus.toggle("quicksettings");
    }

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

    // SUPER+S: qs ipc call quicksettings toggle
    IpcHandler {
        target: "quicksettings"

        function toggle(): void {
            root.toggle(Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0], true);
        }
    }

    // The whole screen, so a click anywhere outside the panel closes it
    PanelWindow {
        visible: root.open
        screen: root.screen

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-quicksettings"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        // The first control, each time it opens
        onVisibleChanged: if (visible) content.nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)

        MouseArea {
            anchors.fill: parent
            onClicked: Menus.close("quicksettings")
        }

        Rectangle {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: Theme.barHeight
            anchors.rightMargin: Theme.gap
            width: 360
            height: content.implicitHeight + 2 * content.inset
            radius: Theme.radius
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            // Clicks on the panel itself don't reach the closing MouseArea behind
            MouseArea {
                anchors.fill: parent
            }

            FocusScope {
                anchors.fill: parent
                focus: true

                Keys.onEscapePressed: Menus.close("quicksettings")

                Column {
                    id: content

                    readonly property int inset: 16

                    anchors.fill: parent
                    anchors.margins: inset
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
                            showFocus: root.keyboard
                            onKeyPressed: root.keyboard = true
                            onClicked: Vpn.toggle()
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
                            showFocus: root.keyboard
                            onKeyPressed: root.keyboard = true
                            onClicked: Audio.toggleMute()
                        }

                        StyledSlider {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - muteButton.width - parent.spacing
                            enabled: Audio.available
                            level: Math.min(Audio.volume, 1)
                            showFocus: root.keyboard
                            onKeyPressed: root.keyboard = true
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
                            showFocus: root.keyboard
                            onKeyPressed: root.keyboard = true
                            onMoved: Brightness.setLevel(value)
                        }
                    }
                }
            }
        }
    }
}
