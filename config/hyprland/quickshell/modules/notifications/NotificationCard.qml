import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import QtQuick
import qs.components
import qs.config
import qs.services

Rectangle {
    id: card

    required property Notification modelData
    readonly property Notification n: modelData
    readonly property NotificationAction defaultAction: n?.actions.find(a => a.identifier === "default") ?? null
    readonly property color tint: n?.urgency === NotificationUrgency.Low ? Qt.alpha(Theme.text, 0.7) : Theme.text
    readonly property int padding: 10
    readonly property int iconSize: 40

    // The sender's own image if it has one (a photo, album art), else the app's icon
    readonly property string icon: !n ? ""
        : resolve(n.image) || resolve(n.appIcon) || resolve(DesktopEntries.byId(n.desktopEntry)?.icon ?? "")

    // A file or URL as it is, a theme icon only if the theme has it
    function resolve(source: string): string {
        const name = source.replace(/^image:\/\/icon\//, "");
        if (!name || name.includes("://"))
            return name;
        if (name.startsWith("/"))
            return "file://" + name;
        return Quickshell.iconPath(name, true);
    }

    width: ListView.view.width
    implicitHeight: content.implicitHeight + 2 * padding

    radius: Theme.radius
    color: Theme.surface
    border.width: 1
    border.color: n?.urgency === NotificationUrgency.Critical ? Theme.urgent : Theme.border

    // Paused while the pointer is over the card, and starts over when it leaves
    Timer {
        interval: card.n ? Notifications.timeout(card.n) : 0
        running: interval > 0 && !hover.hovered
        onTriggered: card.n.expire()
    }

    HoverHandler {
        id: hover
    }

    // The app decides what clicking does, usually raising its window
    MouseArea {
        anchors.fill: parent
        onClicked: card.defaultAction ? card.defaultAction.invoke() : card.n.dismiss()
    }

    Row {
        id: content

        anchors.fill: parent
        anchors.margins: card.padding
        spacing: 10

        IconImage {
            visible: card.icon !== ""
            source: card.icon
            implicitSize: card.iconSize
            asynchronous: false // loading theme icons in the background crashed Quickshell 0.3.2
        }

        Column {
            width: parent.width - (card.icon !== "" ? card.iconSize + parent.spacing : 0)
            spacing: 4

            StyledText {
                width: parent.width - closeButton.width - 6
                visible: text !== ""
                text: card.n?.appName ?? ""
                color: Qt.alpha(card.tint, 0.7)
                font.weight: Font.Normal
                elide: Text.ElideRight
            }

            StyledText {
                width: parent.width
                text: card.n?.summary ?? ""
                color: card.tint
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            StyledText {
                width: parent.width
                visible: text !== ""
                text: card.n?.body ?? ""
                color: card.tint
                font.weight: Font.Normal
                textFormat: Text.StyledText // bodyMarkupSupported in Notifications.qml
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                linkColor: Theme.accent
                onLinkActivated: link => Qt.openUrlExternally(link)
            }

            Row {
                visible: buttons.count > 0
                topPadding: 4
                spacing: 6

                Repeater {
                    id: buttons

                    model: card.n?.actions.filter(a => a.identifier !== "default") ?? []

                    Rectangle {
                        id: button

                        required property NotificationAction modelData

                        width: label.implicitWidth + 20
                        height: 24
                        radius: Theme.radius / 2
                        color: buttonArea.containsMouse ? Theme.border : Qt.alpha(Theme.border, 0.5)

                        StyledText {
                            id: label

                            anchors.centerIn: parent
                            text: button.modelData.text
                        }

                        MouseArea {
                            id: buttonArea

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: button.modelData.invoke()
                        }
                    }
                }
            }
        }
    }

    Icon {
        id: closeButton

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 6
        visible: hover.hovered
        text: "close"

        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            onClicked: card.n.dismiss()
        }
    }
}
