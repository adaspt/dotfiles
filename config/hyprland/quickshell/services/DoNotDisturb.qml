pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

// Pop-ups held back: switched on in quick settings, or by itself while the screen is shared,
// like macOS. Critical ones still show, and everything still goes into the list.
Singleton {
    id: root

    property bool manual: false
    property bool sharing: false
    property bool sharingIgnored: false // switched off by hand during this share
    readonly property bool active: manual || (sharing && !sharingIgnored)

    function toggle(): void {
        if (active) {
            manual = false;
            sharingIgnored = sharing;
        } else {
            manual = true;
        }
    }

    // Screen captures running. Each sends its own start and end, so a screenshot taken while
    // sharing doesn't end the share; Quickshell started during one sees only its end.
    property int captures: 0

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (event.name !== "screencast")
                return;
            root.captures = Math.max(0, root.captures + (event.data.startsWith("1") ? 1 : -1));
            if (root.captures > 0) {
                sharingDelay.start();
            } else {
                sharingDelay.stop();
                root.sharing = false;
                root.sharingIgnored = false;
            }
        }
    }

    // A screenshot is a capture too, for a moment
    Timer {
        id: sharingDelay

        interval: 1000
        onTriggered: root.sharing = true
    }
}
