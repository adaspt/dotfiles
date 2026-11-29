pragma Singleton

import Quickshell
import Quickshell.Networking
import QtQuick

Singleton {
    // Wired first: with both connected, NetworkManager prefers the cable
    readonly property NetworkDevice device: {
        const devices = Networking.devices.values;
        return devices.find(d => d.type === DeviceType.Wired && d.connected)
            ?? devices.find(d => d.type === DeviceType.Wifi && d.connected)
            ?? null;
    }
    readonly property bool wired: device?.type === DeviceType.Wired
    readonly property real signal: device?.networks.values.find(n => n.connected)?.signalStrength ?? 0 // 0 to 1

    // Connected, but NetworkManager's check can't reach the internet (Portal: a login page)
    readonly property bool limited: [NetworkConnectivity.None, NetworkConnectivity.Portal, NetworkConnectivity.Limited]
                                    .includes(Networking.connectivity)

    // Wi-Fi on but not connected: GNOME greys the icon (crossed out is Wi-Fi off)
    readonly property bool dimmed: !device && Networking.wifiEnabled

    // Arcs over a dot, like GNOME's and macOS's, fewer for a weaker signal. GNOME's steps
    // (signalToIcon in its status/network.js): a signal often sits around 60%, and that's full.
    readonly property string icon: !device ? (dimmed ? "wifi" : "wifi_off")
                                 : wired ? (limited ? "public_off" : "lan")
                                 : limited ? "wifi_find"
                                 : signal >= 0.5 ? "wifi"
                                 : signal >= 0.4 ? "wifi_2_bar"
                                 : "wifi_1_bar"
}
