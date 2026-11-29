import QtQuick
import QtQuick.Controls.Basic
import qs.config

// A 0 to 1 slider that follows level and reports moved(). Keys: ←/→ by stepSize, Home/End
// (Slider's own), ↑/↓ to the previous/next control, like Tab. The mouse wheel moves it too.
Slider {
    id: slider

    required property real level
    property bool showFocus: false // the ring, only while using the keyboard
    signal keyPressed

    from: 0
    to: 1
    stepSize: 0.05
    wheelEnabled: true
    implicitHeight: 24

    // Not while dragging: the service's value comes back rounded and would pull the handle
    Binding on value {
        when: !slider.pressed
        value: slider.level
    }

    Keys.onPressed: event => {
        slider.keyPressed();
        if (event.key === Qt.Key_Up || event.key === Qt.Key_Down)
            nextItemInFocusChain(event.key === Qt.Key_Down).forceActiveFocus(Qt.TabFocusReason);
        else
            event.accepted = false; // to the Slider itself
    }

    background: Rectangle {
        x: slider.leftPadding
        y: slider.topPadding + (slider.availableHeight - height) / 2
        width: slider.availableWidth
        height: 6
        radius: 3
        color: Qt.alpha(Theme.text, 0.2) // the on-screen display's bar

        Rectangle {
            width: slider.visualPosition * parent.width
            height: parent.height
            radius: parent.radius
            color: Theme.accent
        }
    }

    handle: Rectangle {
        x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
        y: slider.topPadding + (slider.availableHeight - height) / 2
        width: 16
        height: 16
        radius: 8
        color: Theme.text
        border.width: slider.showFocus && slider.activeFocus ? 3 : 0
        border.color: Theme.accent
    }
}
