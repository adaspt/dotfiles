pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

Singleton {
    id: root

    // Quickshell ignores OnlyShowIn, and these only work in GNOME (or KDE)
    readonly property list<string> hidden: ["org.gnome.Settings", "org.gnome.tweaks", "org.gnome.Tour",
                                            "org.gnome.Yelp", "gnome-system-monitor-kde"]

    // A to Z. NoDisplay ones are already left out.
    readonly property list<DesktopEntry> all: DesktopEntries.applications.values
        .filter(e => !hidden.includes(e.id))
        .sort((a, b) => a.name.localeCompare(b.name))

    readonly property list<string> runningIds: Hyprland.toplevels.values.map(w => entryOf(w)?.id).filter(Boolean)
    readonly property list<DesktopEntry> running: all.filter(e => runningIds.includes(e.id))

    // A window's app id is mostly its .desktop file's name or StartupWMClass. Shown apps first:
    // heuristicLookup can return a NoDisplay twin, like the one T3 Code adds for its links.
    // Without an app id, none: most entries have no StartupWMClass, so "" would match the
    // first of them A to Z, Advanced Network Configuration.
    function entryOf(window: HyprlandToplevel): DesktopEntry {
        const appId = window.wayland?.appId || window.lastIpcObject.class || "";
        if (!appId)
            return null;
        const id = appId.toLowerCase();
        const fallback = DesktopEntries.heuristicLookup(appId)?.id;
        return all.find(e => e.id.toLowerCase() === id || e.startupClass.toLowerCase() === id)
            ?? all.find(e => e.id === fallback)
            ?? null;
    }

    // Lower case, words split by single spaces: "btop++" becomes "btop", "Text-Editor" "text editor"
    function normalize(text: string): string {
        return text.toLowerCase().replace(/[^\p{L}\p{N}]+/gu, " ").trim();
    }

    // Names starting with it, then a word in the name starting with it, then a word in the
    // description or keywords. A to Z within each. Without text, the running apps.
    function search(text: string): list<DesktopEntry> {
        const query = normalize(text);
        if (!query)
            return running;
        const ranked = [];
        for (const entry of all) {
            const name = normalize(entry.name);
            const other = normalize([entry.genericName, entry.comment, ...entry.keywords].join(" "));
            const rank = name.startsWith(query) ? 0
                       : (" " + name).includes(" " + query) ? 1
                       : (" " + other).includes(" " + query) ? 2
                       : -1;
            if (rank >= 0)
                ranked.push({ entry, rank });
        }
        return ranked.sort((a, b) => a.rank - b.rank || a.entry.name.localeCompare(b.entry.name))
                     .map(r => r.entry);
    }

    // Its last used window if it has one, unless fresh asks for a new start.
    // focusHistoryID is only current after Hyprland.refreshToplevels(): 0 is the last focused.
    function open(entry: DesktopEntry, fresh: bool): void {
        const windows = fresh ? [] : Hyprland.toplevels.values.filter(w => entryOf(w)?.id === entry.id);
        if (windows.length > 0) {
            const order = w => w.lastIpcObject.focusHistoryID ?? Infinity;
            const last = windows.reduce((a, b) => order(b) < order(a) ? b : a);
            Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${last.address}" })`);
        } else if (entry.runInTerminal) {
            // execute() ignores Terminal=true. ghostty: the terminal in hypr/binds.lua
            Quickshell.execDetached({ command: ["ghostty", "-e", ...entry.command],
                                      workingDirectory: entry.workingDirectory });
        } else {
            entry.execute();
        }
    }
}
