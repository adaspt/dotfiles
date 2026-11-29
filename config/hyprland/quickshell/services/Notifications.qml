pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root

    readonly property int maxShown: 5
    readonly property int defaultTimeout: 5000 // ms
    // A model rather than a list, so views can animate single additions and removals
    readonly property alias model: server.trackedNotifications
    readonly property int count: server.trackedNotifications.values.length

    // Milliseconds until it closes by itself, 0 for never
    function timeout(n: Notification): int {
        if (n.urgency === NotificationUrgency.Critical)
            return 0;
        // Below 0 when the app leaves it to us, 0 when it asks to stay
        return n.expireTimeout < 0 ? defaultTimeout : n.expireTimeout;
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
            // The new one isn't in the list until this handler returns
            const shown = server.trackedNotifications.values;
            if (shown.length >= root.maxShown)
                (shown.find(o => o.urgency !== NotificationUrgency.Critical) ?? shown[0]).expire();
        }
    }
}
