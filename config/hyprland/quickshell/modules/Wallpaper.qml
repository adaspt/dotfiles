import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.config

PanelWindow {
    required property var modelData
    screen: modelData

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    // Not quickshell-*, so the blur rule in hypr/rules.lua leaves it alone
    WlrLayershell.namespace: "wallpaper"
    color: Theme.bg // until the image loads, or if it's missing

    Image {
        anchors.fill: parent
        source: Theme.wallpaper
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
}
