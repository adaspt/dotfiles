pragma Singleton

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

// The main keyboard's layouts (input sources), as hypr/input.lua sets them
Singleton {
    id: root

    property list<string> layouts: [] // xkb's codes: us, lt
    property int index: 0
    property string name: "" // English (US)
    property var shortNames: ({}) // us: en
    readonly property string code: layouts[index] ?? ""
    readonly property string label: shortNames[code] ?? code // GNOME's: en, lt
    property bool loaded: false
    signal switched // not for the first read

    // Like SUPER+SHIFT+Space (hypr/binds.lua)
    function next(): void {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"]);
    }

    // activelayout comes for each keyboard, so a switch comes as several. A config reload may
    // change the layouts.
    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "activelayout" || event.name === "configreloaded")
                refresh.restart();
        }
    }

    // Again later if a query is still running: it may have missed this change
    Timer {
        id: refresh

        interval: 50
        onTriggered: query.running ? restart() : query.running = true
    }

    Process {
        id: query

        running: true
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const keyboard = JSON.parse(text).keyboards.find(k => k.main);
                if (!keyboard)
                    return;
                const changed = root.loaded && keyboard.active_layout_index !== root.index;
                root.layouts = keyboard.layout.split(",");
                root.index = keyboard.active_layout_index;
                root.name = keyboard.active_keymap;
                root.loaded = true;
                if (changed)
                    root.switched();
            }
        }
    }

    // xkeyboard-config's list, where GNOME gets its short names
    FileView {
        path: "/usr/share/X11/xkb/rules/evdev.xml"
        onLoaded: {
            const names = {};
            // A comment may sit between the name and the short name
            const layout = /<layout>\s*<configItem>\s*<name>([^<]+)<\/name>\s*(?:<!--.*?-->\s*)*<shortDescription>([^<]+)</g;
            const xml = text();
            let match;
            while ((match = layout.exec(xml)) !== null) // no matchAll in Qt's JavaScript
                names[match[1]] = match[2];
            root.shortNames = names;
        }
    }
}
