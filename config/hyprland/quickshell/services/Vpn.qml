pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// NetworkManager's VPNs, WireGuard ones included, through nmcli: Quickshell.Networking only knows
// Wi-Fi and wired devices
Singleton {
    id: root

    property var connections: [] // { uuid, name, state }
    // The one that's on, else the first
    readonly property var connection: connections.find(c => c.state !== "") ?? connections[0] ?? null
    readonly property bool available: connection !== null
    readonly property string name: connection?.name ?? ""
    // nmcli's: activating, activated, deactivating, deactivated (a moment before it's gone), "" when off
    readonly property string state: connection?.state ?? ""
    readonly property bool active: state === "activating" || state === "activated" // like GNOME's toggle
    readonly property bool connected: state === "activated"
    property bool failed: false // for a moment after a connect that didn't work
    property bool wanted: false

    function toggle(): void {
        if (!connection)
            return;
        failed = false;
        wanted = !active;
        if (wanted) {
            connect.command = ["nmcli", "connection", "up", "uuid", connection.uuid];
            connect.running = true;
        } else {
            Quickshell.execDetached(["nmcli", "connection", "down", "uuid", connection.uuid]);
        }
    }

    // Waits until connected or failed. Not a failure when switched off meanwhile.
    Process {
        id: connect

        onExited: exitCode => {
            if (exitCode !== 0 && root.wanted) {
                root.failed = true;
                clearFailed.restart();
            }
        }
    }

    Timer {
        id: clearFailed

        interval: 4000
        onTriggered: root.failed = false
    }

    // A line for each change in NetworkManager, and one at the start
    Process {
        running: true
        command: ["nmcli", "monitor"]
        stdout: SplitParser {
            onRead: refresh.restart()
        }
    }

    // A change comes as several lines. Again later if a query is still running: it may have
    // missed this change.
    Timer {
        id: refresh

        interval: 100
        onTriggered: query.running ? restart() : query.running = true
    }

    // The name last and unescaped, as it may hold colons
    Process {
        id: query

        command: ["nmcli", "-t", "--escape", "no", "-f", "UUID,TYPE,STATE,NAME", "connection", "show"]
        stdout: StdioCollector {
            onStreamFinished: root.connections = text.trim().split("\n")
                .map(line => line.split(":"))
                .filter(f => f[1] === "wireguard" || f[1] === "vpn")
                .map(f => ({ uuid: f[0], state: f[2], name: f.slice(3).join(":") }))
        }
    }
}
