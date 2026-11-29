import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.modules.notifications
import qs.services

// Under the clock, like GNOME's date menu
Menu {
    id: root

    readonly property bool empty: Notifications.kept.length === 0

    name: "today" // SUPER+V, GNOME's
    position: "middle"
    panelWidth: 400
    inset: 16

    onOpened: {
        Notifications.markSeen();
        Notifications.hidePopups(); // they're all here
        list.currentIndex = Menus.keyboard ? 0 : -1;
        list.positionViewAtBeginning();
        (empty ? content : list).forceActiveFocus();
    }
    // The list hides with its last one, and Escape needs something focused to reach the panel
    onEmptyChanged: if (empty && visible) content.forceActiveFocus()

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Column {
        id: content

        width: parent.width
        spacing: 16

        Column {
            spacing: 2

            StyledText {
                text: Qt.formatDate(clock.date, "dddd")
                color: Qt.alpha(Theme.text, 0.7)
                font.weight: Font.Normal
            }

            StyledText {
                text: Qt.formatDate(clock.date, "d MMMM yyyy")
                font.pointSize: 14
            }
        }

        // ↑/↓ choose, Enter runs its default action, Delete dismisses; ↓ past the last to Clear all
        ListView {
            id: list

            // Not count: a ListView doesn't update it while the window is hidden
            visible: !root.empty
            width: parent.width
            height: Math.min(contentHeight, Math.round(root.height * 0.6))
            spacing: 8
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: Notifications.list
            onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

            Keys.onPressed: event => {
                Menus.keyboard = true;
                if (event.key === Qt.Key_Down && currentIndex === count - 1)
                    clearButton.forceActiveFocus(Qt.TabFocusReason);
                else if (event.key === Qt.Key_Down)
                    currentIndex++;
                else if (event.key === Qt.Key_Up)
                    currentIndex = Math.max(currentIndex - 1, 0);
                else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && currentItem)
                    currentItem.activate();
                else if (event.key === Qt.Key_Delete && currentItem)
                    currentItem.n.dismiss();
                else
                    return;
                event.accepted = true;
            }

            delegate: NotificationCard {
                current: Menus.keyboard && ListView.isCurrentItem && list.activeFocus
                color: Qt.alpha(Theme.border, 0.35) // a pop-up's surface would vanish on the panel's
                onUsed: Menus.close(root.name)
            }

            // No displaced transition: it fixes where the others go when a card arrives, before
            // the card has grown to its height, and they'd overlap it
        }

        Column {
            visible: root.empty
            width: parent.width
            topPadding: 16
            bottomPadding: 16
            spacing: 6

            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "notifications"
                color: Qt.alpha(Theme.text, 0.4)
                font.pixelSize: 32
            }

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "No notifications"
                color: Qt.alpha(Theme.text, 0.6)
                font.weight: Font.Normal
            }
        }

        Rectangle {
            id: clearButton

            anchors.right: parent.right
            visible: !root.empty
            width: clearLabel.implicitWidth + 20
            height: 26
            radius: Theme.radius / 2
            color: clearArea.containsMouse ? Theme.border : Qt.alpha(Theme.border, 0.5) // a card's action buttons'
            border.width: Menus.keyboard && activeFocus ? 2 : 0
            border.color: Theme.accent
            activeFocusOnTab: true

            Keys.onPressed: event => {
                Menus.keyboard = true;
                if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                    Notifications.clear();
                else if (event.key === Qt.Key_Up)
                    list.forceActiveFocus(Qt.TabFocusReason);
                else
                    return;
                event.accepted = true;
            }

            StyledText {
                id: clearLabel

                anchors.centerIn: parent
                text: "Clear all"
            }

            MouseArea {
                id: clearArea

                anchors.fill: parent
                hoverEnabled: true
                onClicked: Notifications.clear()
            }
        }
    }
}
