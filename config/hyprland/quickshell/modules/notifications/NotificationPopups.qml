import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import qs.config
import qs.services

PanelWindow {
    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    // Not the ListView's count: it doesn't update while the window is hidden
    visible: Notifications.count > 0

    anchors {
        top: true
        right: true
    }
    // Below the bar instead of over it, and in line with the windows, whose top gap is 0
    exclusionMode: ExclusionMode.Normal
    margins.right: Theme.gap
    implicitWidth: 350
    // The list is empty for a moment when the window shows, and 0 high is a Wayland error
    implicitHeight: Math.max(list.contentHeight, 1)
    color: "transparent"
    WlrLayershell.namespace: "quickshell-notifications"

    ListView {
        id: list

        anchors.fill: parent
        model: Notifications.model
        // The model adds at the end; this puts the newest on top
        verticalLayoutDirection: ListView.BottomToTop
        spacing: Theme.gap
        interactive: false

        delegate: NotificationCard {}

        add: Transition {
            NumberAnimation {
                property: "x"
                from: list.width
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
        displaced: Transition {
            NumberAnimation {
                property: "y"
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }
}
