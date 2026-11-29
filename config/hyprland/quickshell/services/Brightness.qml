pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// The laptop screen's backlight; nothing on desktops
Singleton {
    id: root

    property string device: ""
    property int max: 0
    property int raw: 0
    readonly property bool available: device !== "" && max > 0
    // 0 to 1 on brightnessctl's -e4 curve (hypr/binds.lua), where each key press is an even step
    readonly property real level: available ? Math.pow(raw / max, 1 / 4) : 0

    readonly property string icon: level < 0.34 ? "brightness_low"
                                 : level < 0.67 ? "brightness_medium"
                                 : "brightness_high"

    // brightnessctl -m prints "device,class,current,percent,max", a line per device
    Process {
        running: true
        command: ["brightnessctl", "--class", "backlight", "-m", "info"]
        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.split("\n")[0].split(",");
                if (fields.length === 5) {
                    root.max = parseInt(fields[4]);
                    root.device = fields[0];
                }
            }
        }
    }

    // Sends a change for brightnessctl's writes; not for hardware that sets it by itself
    FileView {
        path: root.device ? `/sys/class/backlight/${root.device}/brightness` : ""
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.raw = parseInt(text())
    }
}
