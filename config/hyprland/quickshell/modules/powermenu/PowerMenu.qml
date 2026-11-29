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

    readonly property bool open: Menus.current === "powermenu"
    property ShellScreen screen: Quickshell.screens[0]
    property int current: -1 // the row the keyboard or mouse is on
    property int armed: -1   // the row waiting for its confirming second press

    onCurrentChanged: if (current !== armed) armed = -1

    readonly property var actions: [
        { icon: "lock", label: "Lock", command: ["loginctl", "lock-session"] },
        { icon: "bedtime", label: "Suspend", command: ["systemctl", "suspend"] },
        // hyprshutdown asks apps to close properly, then exits Hyprland
        { icon: "logout", label: "Log out", confirm: true,
          command: ["hyprshutdown", "--top-label", "Logging out..."] },
        { icon: "restart_alt", label: "Reboot", confirm: true,
          command: ["hyprshutdown", "--top-label", "Rebooting...", "--post-cmd", "systemctl reboot"] },
        { icon: "power_settings_new", label: "Power off", confirm: true,
          command: ["hyprshutdown", "--top-label", "Shutting down...", "--post-cmd", "systemctl poweroff"] },
    ]

    function toggle(screen: ShellScreen): void {
        if (!open) {
            root.screen = screen;
            current = -1;
            armed = -1;
            pointer.reset();
        }
        Menus.toggle("powermenu");
    }

    function activate(index: int): void {
        const action = actions[index];
        if (action.confirm && armed !== index) {
            armed = index;
            return;
        }
        Menus.close("powermenu");
        // Detached, so hyprshutdown outlives Quickshell when Hyprland exits
        Quickshell.execDetached(action.command);
    }

    // SUPER+Escape: qs ipc call powermenu toggle
    IpcHandler {
        target: "powermenu"

        function toggle(): void {
            root.toggle(Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]);
            if (root.open)
                root.current = 0;
        }
    }

    // The whole screen, so a click anywhere outside the menu closes it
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
        WlrLayershell.namespace: "quickshell-powermenu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        MouseArea {
            anchors.fill: parent
            onClicked: Menus.close("powermenu")
        }

        Rectangle {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: Theme.barHeight
            anchors.rightMargin: Theme.gap
            width: 180
            height: rows.implicitHeight + 2 * Theme.gap
            radius: Theme.radius
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            focus: true
            Keys.onPressed: event => {
                const count = root.actions.length;
                if (event.key === Qt.Key_Escape)
                    Menus.close("powermenu");
                else if (event.key === Qt.Key_Down)
                    root.current = (root.current + 1) % count;
                else if (event.key === Qt.Key_Up)
                    root.current = root.current <= 0 ? count - 1 : root.current - 1;
                else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && root.current >= 0)
                    root.activate(root.current);
                else
                    return;
                event.accepted = true;
            }

            // Clicks between the rows don't reach the closing MouseArea behind
            MouseArea {
                anchors.fill: parent
            }

            Column {
                id: rows

                anchors.fill: parent
                anchors.margins: Theme.gap

                PointerMoves {
                    id: pointer

                    onMoved: position => {
                        const row = rows.childAt(position.x, position.y);
                        if (row?.index !== undefined)
                            root.current = row.index;
                    }
                }

                Repeater {
                    model: root.actions

                    Rectangle {
                        id: row

                        required property var modelData
                        required property int index
                        readonly property bool armed: root.armed === index

                        width: rows.width
                        height: 30
                        radius: Theme.radius / 2
                        color: armed ? Theme.urgent
                             : root.current === index ? Theme.border
                             : "transparent"

                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 10

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: row.modelData.icon
                                color: row.armed ? Theme.bg : Theme.text
                            }

                            StyledText {
                                anchors.verticalCenter: parent.verticalCenter
                                text: row.armed ? row.modelData.label + "?" : row.modelData.label
                                color: row.armed ? Theme.bg : Theme.text
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.activate(row.index)
                        }
                    }
                }
            }
        }
    }
}
