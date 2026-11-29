import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import QtQuick
import qs.components
import qs.config
import qs.services

Menu {
    id: root

    readonly property string query: input.text
    readonly property bool searching: Apps.normalize(query) !== "" // else the running apps show
    property int current: 0
    readonly property list<DesktopEntry> results: Apps.search(query)
    readonly property int rowHeight: 36
    readonly property int maxRows: 9 // all with Ctrl+1 to 9 in sight

    name: "launcher" // SUPER+Space
    position: "spotlight"
    panelWidth: 600

    onResultsChanged: current = 0
    onOpened: {
        input.text = "";
        current = 0; // results may not change, when the last search was empty too
        pointer.reset();
        Hyprland.refreshToplevels(); // for which window Apps.open() goes to
    }

    // The number row by its place, not what it types: in the lt layout it types ą, č, ę...
    // xkb keycodes 10 to 18 are 1 to 9.
    function numberKey(event: KeyEvent): int {
        const n = event.nativeScanCode - 9;
        return n >= 1 && n <= 9 ? n : 0;
    }

    function activate(index: int, fresh: bool): void {
        const entry = results[index];
        if (!entry)
            return;
        Menus.close(name);
        Apps.open(entry, fresh);
    }

    // The shortcut column's width, the same on every row
    TextMetrics {
        id: shortcutWidth

        font.family: Theme.font
        font.pointSize: Theme.fontSize
        text: "Ctrl+0"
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

                // Ctrl+1 to 9 open those rows, with Shift a new window, like Ctrl+Enter
                Keys.onPressed: event => {
                    const count = root.results.length;
                    const number = event.modifiers & Qt.ControlModifier ? root.numberKey(event) : 0;
                    if (number > 0)
                        root.activate(number - 1, (event.modifiers & Qt.ShiftModifier) !== 0);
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

                    anchors.right: shortcut.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.searching && Apps.runningIds.includes(row.modelData.id)
                    width: 6
                    height: 6
                    radius: 3
                    color: Theme.accent
                }

                // As wide on every row, so the dots line up
                StyledText {
                    id: shortcut

                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: shortcutWidth.width
                    horizontalAlignment: Text.AlignRight
                    text: row.index < 9 ? `Ctrl+${row.index + 1}` : ""
                    color: Qt.alpha(Theme.text, 0.45)
                    font.weight: Font.Normal
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: mouse => root.activate(row.index, (mouse.modifiers & Qt.ControlModifier) !== 0)
                }
            }
        }
    }
}
