pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

// Which pop-up is open and where: one at a time, as they'd cover each other and take the keyboard
Singleton {
    id: root

    property string current: "" // a Menu's name, or none
    property ShellScreen screen: Quickshell.screens[0]
    // Opened by its shortcut, or a key pressed since: focus rings show only then
    property bool keyboard: false

    // The open one closes first: changing the screen under it would move it there.
    // Then screen and keyboard, which the new one reads as it opens.
    function toggle(name: string, screen: ShellScreen, byKeyboard: bool): void {
        const opening = current !== name;
        current = "";
        if (!opening)
            return;
        root.screen = screen;
        keyboard = byKeyboard;
        current = name;
    }

    function close(name: string): void {
        if (current === name)
            current = "";
    }

    function isOpen(name: string, screen: ShellScreen): bool {
        return current === name && root.screen === screen;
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
