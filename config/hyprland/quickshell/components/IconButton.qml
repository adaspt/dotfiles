import QtQuick
import qs.config

// An icon to click, or Space/Enter while focused; ↑/↓ go to the previous/next control,
// like StyledSlider
Rectangle {
    id: button

    required property string icon
    property bool showFocus: false // the ring, only while using the keyboard
    signal clicked
    signal keyPressed

    implicitWidth: 32
    implicitHeight: 32
    radius: Theme.radius / 2
    color: mouse.containsMouse ? Theme.border : "transparent"
    border.width: showFocus && activeFocus ? 2 : 0
    border.color: Theme.accent
    activeFocusOnTab: true

    Keys.onPressed: event => {
        button.keyPressed();
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
            button.clicked();
        else if (event.key === Qt.Key_Up || event.key === Qt.Key_Down)
            nextItemInFocusChain(event.key === Qt.Key_Down).forceActiveFocus(Qt.TabFocusReason);
        else
            event.accepted = false;
    }

    Icon {
        anchors.centerIn: parent
        text: button.icon
        font.pixelSize: 20
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        onClicked: button.clicked()
    }
}
