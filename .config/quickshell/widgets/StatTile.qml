import QtQuick
import qs

// A value over its label, used by the Controls popover and the sidecar's System card
Rectangle {
    id: root

    property alias label: label.text
    property alias value: value.text
    property alias valueColor: value.color

    implicitHeight: 57
    color: Theme.inset
    radius: Theme.insetRadius

    NumberText {
        id: value
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 20
    }

    SmallLabel {
        id: label
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 40
    }
}
