import QtQuick
import qs
import qs.widgets

// The buttons on and below the cards
Rectangle {
    id: root

    property alias text: label.text
    property alias textColor: label.color
    property alias textWeight: label.font.weight
    property color background: Theme.inset
    property color hoverBackground: Theme.selected

    signal clicked()

    implicitWidth: label.implicitWidth + 24
    implicitHeight: 32
    radius: 8
    color: area.containsMouse ? hoverBackground : background

    BodyText {
        id: label
        anchors.centerIn: parent
        color: Theme.muted
        font.pixelSize: 12
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
