pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

// Which pop-up is open: one at a time, as they'd cover each other and take the keyboard
Singleton {
    id: root

    property string current: "" // "launcher", "powermenu", "quicksettings", or none

    function toggle(name: string): void {
        current = current === name ? "" : name;
    }

    function close(name: string): void {
        if (current === name)
            current = "";
    }

    // Switching workspace means moving on, and the menu would keep the keyboard from its windows.
    // Showing or hiding the scratchpad doesn't change focusedWorkspace, only sends activespecial.
    Connections {
        target: Hyprland

        function onFocusedWorkspaceChanged(): void {
            root.current = "";
        }

        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "activespecial")
                root.current = "";
        }
    }
}
