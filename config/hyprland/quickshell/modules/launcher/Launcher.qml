import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import qs.components
import qs.config
import qs.services

Scope {
    id: root

    readonly property bool open: Menus.current === "launcher"
    property ShellScreen screen: Quickshell.screens[0]
    readonly property string query: input.text
    readonly property bool searching: Apps.normalize(query) !== "" // else the running apps show
    property int current: 0
    readonly property list<DesktopEntry> results: Apps.search(query)
    readonly property int rowHeight: 36
    readonly property int maxRows: 8

    onResultsChanged: current = 0

    function toggle(): void {
        if (!open) {
            screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0];
            input.text = "";
            current = 0; // results may not change, when the last search was empty too
            pointer.reset();
            Hyprland.refreshToplevels(); // for which window Apps.open() goes to
        }
        Menus.toggle("launcher");
    }

    function activate(index: int, fresh: bool): void {
        const entry = results[index];
        if (!entry)
            return;
        Menus.close("launcher");
        Apps.open(entry, fresh);
    }

    // SUPER+Space: qs ipc call launcher toggle
    IpcHandler {
        target: "launcher"

        function toggle(): void {
            root.toggle();
        }
    }

    // The whole screen, so a click anywhere outside the launcher closes it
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
        WlrLayershell.namespace: "quickshell-launcher"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        MouseArea {
            anchors.fill: parent
            onClicked: Menus.close("launcher")
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: Math.round(parent.height / 4) // where Spotlight sits
            width: 600
            height: column.implicitHeight
            radius: Theme.radius
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            // Clicks on the launcher itself don't reach the closing MouseArea behind
            MouseArea {
                anchors.fill: parent
            }

            Column {
                id: column

                width: parent.width

                Item {
                    width: parent.width
                    height: 52

                    Icon {
                        id: searchIcon

                        anchors.left: parent.left
                        anchors.leftMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: "search"
                        color: Theme.border
                        font.pixelSize: 22
                    }

                    TextInput {
                        id: input

                        anchors.left: searchIcon.right
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        focus: true
                        color: Theme.text
                        selectionColor: Theme.accent
                        selectedTextColor: Theme.bg
                        font.family: Theme.font
                        font.pointSize: 14

                        Text {
                            visible: input.text === ""
                            text: "Search"
                            color: Theme.border
                            font: input.font
                        }

                        Keys.onPressed: event => {
                            const count = root.results.length;
                            if (event.key === Qt.Key_Escape)
                                Menus.close("launcher");
                            else if ((event.key === Qt.Key_Down || event.key === Qt.Key_Tab) && count > 0)
                                root.current = (root.current + 1) % count;
                            else if ((event.key === Qt.Key_Up || event.key === Qt.Key_Backtab) && count > 0)
                                root.current = (root.current - 1 + count) % count;
                            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                                root.activate(root.current, (event.modifiers & Qt.ControlModifier) !== 0);
                            else
                                return;
                            event.accepted = true;
                        }
                    }
                }

                Rectangle {
                    visible: list.count > 0
                    width: parent.width
                    height: 1
                    color: Theme.border
                }

                ListView {
                    id: list

                    // Here, not on the rows: ListView sets its rows' x to 0
                    x: Theme.gap
                    width: parent.width - 2 * Theme.gap
                    height: count > 0 ? Math.min(count, root.maxRows) * root.rowHeight + topMargin + bottomMargin : 0
                    topMargin: Theme.gap
                    bottomMargin: Theme.gap
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: root.results
                    currentIndex: root.current

                    PointerMoves {
                        id: pointer

                        // A ListView puts it on its contentItem, so this is already in content coordinates
                        onMoved: position => {
                            const index = list.indexAt(position.x, position.y);
                            if (index >= 0)
                                root.current = index;
                        }
                    }

                    delegate: Rectangle {
                        id: row

                        required property DesktopEntry modelData
                        required property int index

                        width: list.width
                        height: root.rowHeight
                        radius: Theme.radius / 2
                        color: root.current === index ? Theme.border : "transparent"

                        IconImage {
                            id: appIcon

                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                            implicitSize: 24
                            asynchronous: false // see NotificationCard.qml
                        }

                        StyledText {
                            anchors.left: appIcon.right
                            anchors.leftMargin: 12
                            anchors.right: dot.left
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.name
                            font.pointSize: 11
                            font.weight: Font.Normal
                            elide: Text.ElideRight
                        }

                        // Running, so Enter goes to its window. Without a search every row is.
                        Rectangle {
                            id: dot

                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            visible: root.searching && Apps.runningIds.includes(row.modelData.id)
                            width: 6
                            height: 6
                            radius: 3
                            color: Theme.accent
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: mouse => root.activate(row.index, (mouse.modifiers & Qt.ControlModifier) !== 0)
                        }
                    }
                }
            }
        }
    }
}
