import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.config
import qs.services

// A pop-up panel: one open at a time (Menus), with the keyboard while open; Escape or a click
// outside closes it. Its name is its IPC target, for hypr/binds.lua: qs ipc call <name> toggle.
// Its children go in the panel, as wide as it; the panel is as high as they are.
PanelWindow {
    id: menu

    required property string name
    // "right": under the bar at the right edge; "middle": centred under the bar;
    // "spotlight": centred, a quarter down the screen
    property string position: "right"
    required property int panelWidth
    property int inset: 0 // around the children
    default property alias content: body.data
    signal opened

    visible: Menus.current === name
    screen: Menus.screen
    onVisibleChanged: if (visible) opened()

    // The whole screen, so a click anywhere outside the panel closes it
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-" + name
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    IpcHandler {
        target: menu.name

        function toggle(): void {
            Menus.toggle(menu.name, Screens.focused, true);
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Menus.close(menu.name)
    }

    Rectangle {
        x: menu.position === "right" ? parent.width - width - Theme.gap : Math.round((parent.width - width) / 2)
        y: menu.position === "spotlight" ? Math.round(parent.height / 4) : Theme.barHeight
        width: menu.panelWidth
        height: body.height + 2 * menu.inset
        radius: Theme.radius
        color: Theme.surface
        border.width: 1
        border.color: Theme.border

        // Clicks on the panel itself don't reach the closing MouseArea behind
        MouseArea {
            anchors.fill: parent
        }

        FocusScope {
            id: body

            x: menu.inset
            y: menu.inset
            width: parent.width - 2 * menu.inset
            height: childrenRect.height
            focus: true

            Keys.onEscapePressed: Menus.close(menu.name)
        }
    }
}
