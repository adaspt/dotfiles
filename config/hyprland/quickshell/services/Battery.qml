pragma Singleton

import Quickshell
import Quickshell.Services.UPower
import QtQuick

Singleton {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool available: device.isLaptopBattery // false on desktops
    readonly property bool ready: device.ready
    readonly property int percent: Math.round(device.percentage * 100) // percentage is 0 to 1
    readonly property bool charging: !UPower.onBattery
    readonly property bool low: !charging && percent <= 20
    readonly property bool critical: !charging && percent <= 10

    readonly property string icon: charging ? "battery_android_bolt"
                                 : critical ? "battery_android_alert"
                                 : percent >= 95 ? "battery_android_full"
                                 : "battery_android_" + Math.floor(percent * 7 / 100) // 0 to 6 bars

    // The lowest level warned about since the last charge, so each warning comes once
    property int warnedAt: 100

    onReadyChanged: warn()
    onPercentChanged: warn()
    onChargingChanged: warn()

    function warn(): void {
        if (!available || !ready)
            return;
        if (charging) {
            warnedAt = 100;
            return;
        }
        // 5 first: dropping straight below it gets only the critical warning
        for (const level of [5, 10]) {
            if (percent <= level && warnedAt > level) {
                warnedAt = level;
                Quickshell.execDetached(["notify-send", "--urgency", level === 5 ? "critical" : "normal",
                                         "--icon", "battery-caution", "Battery low", percent + "% left"]);
                return;
            }
        }
    }
}
