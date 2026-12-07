import QtQuick
import qs

// A 44px button with a stroke icon
Rectangle {
    id: root

    property alias icon: icon.name
    property alias iconColor: icon.color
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
