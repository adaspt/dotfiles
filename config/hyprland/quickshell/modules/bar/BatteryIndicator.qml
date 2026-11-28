import QtQuick
import qs.components
import qs.config
import qs.services

Row {
    id: indicator

    readonly property color tint: Battery.critical ? Theme.urgent
                                : Battery.low ? Theme.warning
                                : Theme.text

    visible: Battery.available
    spacing: 2

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        text: Battery.icon
        color: indicator.tint
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: Battery.percent + "%"
        color: indicator.tint
    }
}
