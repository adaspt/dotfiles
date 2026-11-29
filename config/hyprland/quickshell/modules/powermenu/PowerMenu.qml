import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.services

Menu {
    id: root

    property int current: -1 // the row the keyboard or mouse is on
    property int armed: -1   // the row waiting for its confirming second press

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

    name: "powermenu" // SUPER+Escape
    panelWidth: 180
    inset: Theme.gap

    onCurrentChanged: if (current !== armed) armed = -1
    // From the keyboard on the first row, ready for Enter
    onOpened: {
        current = Menus.keyboard ? 0 : -1;
        armed = -1;
        pointer.reset();
    }

    function activate(index: int): void {
        const action = actions[index];
        if (action.confirm && armed !== index) {
            armed = index;
            return;
        }
        Menus.close(name);
        // Detached, so hyprshutdown outlives Quickshell when Hyprland exits
        Quickshell.execDetached(action.command);
    }

    Column {
        id: rows

        width: parent.width
        focus: true

        Keys.onPressed: event => {
            const count = root.actions.length;
            if (event.key === Qt.Key_Down)
                root.current = (root.current + 1) % count;
            else if (event.key === Qt.Key_Up)
                root.current = root.current <= 0 ? count - 1 : root.current - 1;
            else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && root.current >= 0)
                root.activate(root.current);
            else
                return;
            event.accepted = true;
        }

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
