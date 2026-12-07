import QtQuick
import qs

// A button with a stroke icon, 44px unless overridden
Rectangle {
    id: root

    property alias icon: icon.name
    property alias iconColor: icon.color
    property alias iconSize: icon.size
    property color background: Theme.inset
    property color hoverBackground: Theme.selected

    signal clicked()

    implicitWidth: Theme.buttonSize
    implicitHeight: Theme.buttonSize
    radius: Theme.insetRadius
    color: area.containsMouse ? hoverBackground : background

    StrokeIcon {
        id: icon
        anchors.centerIn: parent
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
