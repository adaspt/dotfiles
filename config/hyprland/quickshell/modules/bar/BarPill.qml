import QtQuick
import qs.config

// A bar button whose content needs a background to read as one: several icons, or text. Lit on
// hover and while its pop-up is open. A single icon lights up by itself instead (PowerButton).
Rectangle {
    id: pill

    property bool open: false
    default property alias content: row.data
    property alias spacing: row.spacing
    signal clicked

    implicitWidth: row.implicitWidth + 16
    implicitHeight: Theme.pillSize
    radius: Theme.radius / 2
    color: hover.hovered || open ? Theme.border : "transparent" // an inactive workspace pill's

    Behavior on color {
        ColorAnimation {
            duration: 100
        }
    }

    HoverHandler {
        id: hover
    }

    MouseArea {
        anchors.fill: parent
        onClicked: pill.clicked()
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 10
    }
}
