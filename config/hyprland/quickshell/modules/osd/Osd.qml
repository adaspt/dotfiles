import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.config
import qs.services

// Volume, microphone and brightness for a moment after their keys, like GNOME's.
// The keys show it (hypr/binds.lua), not the values changing: hypridle dims the screen
// and restores it, and that shouldn't pop up. The keyboard layout shows when it changes,
// however it's switched; the key would show it before the new name is known.
Scope {
    id: root

    property string kind: "volume" // or "mic", "brightness", "layout"
    property bool shown: false

    readonly property string icon: kind === "mic" ? (Audio.micMuted ? "mic_off" : "mic")
                                 : kind === "brightness" ? Brightness.icon
                                 : kind === "layout" ? "keyboard"
                                 : Audio.icon
    // Text instead of a level bar
    readonly property string text: kind === "mic" ? (Audio.micMuted ? "Microphone off" : "Microphone on")
                                 : kind === "layout" ? Keyboard.name
                                 : ""
    readonly property real level: kind === "brightness" ? Brightness.level : Math.min(Audio.volume, 1)
    // Also starts Brightness with the shell: a singleton starts on first use, and at the first
    // key press it wouldn't have found the backlight yet
    readonly property bool backlight: Brightness.available

    function show(what: string): void {
        kind = what;
        shown = true;
        hide.restart();
    }

    // qs ipc call osd volume. Not "show": qs takes that for its own "qs ipc show".
    IpcHandler {
        target: "osd"

        function volume(): void {
            root.show("volume");
        }

        function mic(): void {
            root.show("mic");
        }

        function brightness(): void {
            if (root.backlight) // without one an empty bar would mean nothing
                root.show("brightness");
        }
    }

    Connections {
        target: Keyboard

        function onSwitched(): void {
            root.show("layout");
        }
    }

    Timer {
        id: hide

        interval: 1500
        onTriggered: root.shown = false
    }

    PanelWindow {
        // Stays mapped while it fades out
        visible: root.shown || pill.opacity > 0
        screen: Screens.primary

        anchors.bottom: true
        margins.bottom: Math.round(screen.height / 8)
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: pill.width
        implicitHeight: pill.height
        color: "transparent"
        mask: Region {} // clicks go through to what's below
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-osd"

        Rectangle {
            id: pill

            width: 260
            height: 48
            radius: height / 2
            color: Theme.surface
            border.width: 1
            border.color: Theme.border
            opacity: root.shown ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 150
                }
            }

            Icon {
                id: icon

                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                text: root.icon
                font.pixelSize: 22
            }

            // Muted shows where the volume will come back to, greyed
            Rectangle {
                visible: root.text === ""
                anchors.left: icon.right
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                height: 6
                radius: 3
                color: Qt.alpha(Theme.text, 0.2)

                Rectangle {
                    width: parent.width * root.level
                    height: parent.height
                    radius: parent.radius
                    color: root.kind === "volume" && Audio.muted ? Theme.border : Theme.accent
                }
            }

            StyledText {
                visible: root.text !== ""
                anchors.left: icon.right
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: root.text
                font.pointSize: 11
            }
        }
    }
}
