pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

// Every notification stays in the list (the Today panel) until dismissed or withdrawn by its
// app; a pop-up only shows it for a while
Singleton {
    id: root

    readonly property int maxShown: 5 // pop-ups at once
    readonly property int maxKept: 50
    readonly property int defaultTimeout: 5000 // ms
    // Transient ones aren't worth keeping, like a volume change. Oldest first.
    readonly property var kept: server.trackedNotifications.values.filter(n => !n.transient)
    property var popups: [] // oldest first
    // Models rather than lists, so views can animate single additions and removals
    readonly property ScriptModel list: ScriptModel {
        values: root.kept.slice().reverse() // newest first
    }
    readonly property ScriptModel popupModel: ScriptModel {
        values: root.popups
    }

    // Unread: kept ones newer than the Today panel last showed. Ids only grow, and a dismissed or
    // withdrawn one no longer counts.
    property int seenId: 0
    readonly property bool unread: kept.some(n => n.id > seenId)

    function markSeen(): void {
        seenId = Math.max(seenId, ...kept.map(n => n.id));
    }

    // When each arrived, by id: the standard has no time, so it's noted here. An app updating
    // one in place keeps its first time, as in GNOME.
    property var arrived: ({})

    // "now", "5 min ago", "14:32", "Yesterday", "3 Nov". Ticks with the clock. Minutes on the
    // clock's face, like the bar's: the clock's date is on the minute, so 11:46:39 to 11:48:00
    // is 2 min.
    function age(n: Notification): string {
        const time = n ? arrived[n.id] : undefined;
        if (!time)
            return "";
        const now = clock.date;
        const minutes = Math.floor(now / 60000) - Math.floor(time / 60000);
        const yesterday = new Date(now.getFullYear(), now.getMonth(), now.getDate() - 1);
        return minutes < 1 ? "now"
             : minutes < 60 ? `${minutes} min ago`
             : time.toDateString() === now.toDateString() ? Qt.formatTime(time, "HH:mm")
             : time.toDateString() === yesterday.toDateString() ? "Yesterday"
             : Qt.formatDate(time, "d MMM");
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    // Milliseconds a pop-up shows, 0 for until dismissed
    function timeout(n: Notification): int {
        if (n.urgency === NotificationUrgency.Critical)
            return 0;
        // Below 0 when the app leaves it to us, 0 when it asks to stay
        return n.expireTimeout < 0 ? defaultTimeout : n.expireTimeout;
    }

    // Into the list only; a transient one goes
    function hidePopup(n: Notification): void {
        popups = popups.filter(p => p !== n);
        if (n.transient)
            n.expire();
    }

    // The Today panel shows them all
    function hidePopups(): void {
        for (const n of popups)
            hidePopup(n);
    }

    function clear(): void {
        for (const n of server.trackedNotifications.values.slice())
            n.dismiss();
    }

    // Ones already up would show in the share too
    Connections {
        target: DoNotDisturb

        function onActiveChanged(): void {
            if (DoNotDisturb.active)
                for (const n of root.popups)
                    if (n.urgency !== NotificationUrgency.Critical)
                        root.hidePopup(n);
        }
    }

    // SUPER+SHIFT+N: qs ipc call notifications clear
    IpcHandler {
        target: "notifications"

        function clear(): void {
            root.clear();
        }
    }

    NotificationServer {
        id: server

        actionsSupported: true
        imageSupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true

        onNotification: n => {
            // Untracked notifications are dropped as soon as this handler returns
            n.tracked = true;
            root.arrived[n.id] = new Date();
            n.closed.connect(() => {
                root.popups = root.popups.filter(p => p !== n);
                delete root.arrived[n.id];
            });

            // The oldest go first, critical ones last. The new one isn't in the list until
            // this handler returns.
            const all = server.trackedNotifications.values;
            if (all.length >= root.maxKept)
                (all.find(o => o.urgency !== NotificationUrgency.Critical) ?? all[0]).expire();

            // Straight into the list while it's on screen, or held back by Do Not Disturb: unread
            // then, so the clock's dot shows it
            const today = Menus.current === "today";
            if (today)
                root.seenId = n.id;
            if (today || (DoNotDisturb.active && n.urgency !== NotificationUrgency.Critical)) {
                if (n.transient)
                    n.expire();
                return;
            }
            if (root.popups.length >= root.maxShown)
                root.hidePopup(root.popups.find(o => o.urgency !== NotificationUrgency.Critical) ?? root.popups[0]);
            root.popups = [...root.popups, n];
        }
    }
}
