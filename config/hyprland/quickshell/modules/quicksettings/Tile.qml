import QtQuick
import qs.components
import qs.config

// A setting to switch on and off, two to a row in a Grid: click, or Space/Enter while focused.
// The arrows move between tiles, and ↑/↓ past the first or last row on to the other controls.
Rectangle {
    id: tile

    required property string icon
    required property string title
    property string subtitle: ""
    property bool checked: false
    property bool showFocus: false // the ring, only while using the keyboard
    signal clicked
    signal keyPressed

    readonly property color textColor: checked ? Theme.bg : Theme.text
    readonly property color baseColor: checked ? Theme.accent : Theme.border

    width: (parent.width - (parent.columns - 1) * parent.spacing) / parent.columns
    height: 56
    radius: Theme.radius
    color: mouse.containsMouse ? Qt.lighter(baseColor, 1.15) : baseColor
    border.width: showFocus && activeFocus ? 2 : 0
    border.color: checked ? Theme.text : Theme.accent // seen on either
    activeFocusOnTab: true

    function move(step: int): void {
        const tiles = Array.from(parent.children).filter(t => t.visible && t.activeFocusOnTab);
        const index = tiles.indexOf(tile) + step;
        if (index >= 0 && index < tiles.length)
            tiles[index].forceActiveFocus(Qt.TabFocusReason);
        else if (Math.abs(step) > 1)
            tiles[step > 0 ? tiles.length - 1 : 0].nextItemInFocusChain(step > 0).forceActiveFocus(Qt.TabFocusReason);
    }

    Keys.onPressed: event => {
        tile.keyPressed();
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
            tile.clicked();
        else if (event.key === Qt.Key_Left || event.key === Qt.Key_Right)
            move(event.key === Qt.Key_Right ? 1 : -1);
        else if (event.key === Qt.Key_Up || event.key === Qt.Key_Down)
            move(event.key === Qt.Key_Down ? parent.columns : -parent.columns);
        else
            event.accepted = false;
    }

    Icon {
        id: glyph

        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        text: tile.icon
        color: tile.textColor
        font.pixelSize: 20
    }

    Column {
        anchors.left: glyph.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter

        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: tile.title
            color: tile.textColor
        }

        StyledText {
            visible: text !== ""
            width: parent.width
            elide: Text.ElideRight
            text: tile.subtitle
            color: Qt.alpha(tile.textColor, 0.75)
            font.pointSize: 9
            font.weight: Font.Normal
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        onClicked: tile.clicked()
    }
}
