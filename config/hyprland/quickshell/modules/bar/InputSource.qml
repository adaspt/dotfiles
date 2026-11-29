import QtQuick
import qs.components
import qs.services

// The keyboard layout, like GNOME's: only with more than one, and a click switches to the next
BarPill {
    visible: Keyboard.layouts.length > 1
    onClicked: Keyboard.next()

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: Keyboard.label
    }
}
