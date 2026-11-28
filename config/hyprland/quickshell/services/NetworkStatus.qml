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

    readonly property string icon: !device ? (Networking.wifiEnabled ? "signal_wifi_off" : "wifi_off")
                                 : wired ? (limited ? "public_off" : "lan")
                                 : limited ? "signal_wifi_bad"
                                 : ["signal_wifi_0_bar", "network_wifi_1_bar", "network_wifi_2_bar",
                                    "network_wifi_3_bar", "signal_wifi_4_bar"][Math.round(signal * 4)]
}
