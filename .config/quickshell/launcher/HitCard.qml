import QtQuick
import QtQuick.Effects
import qs
import qs.widgets

// One of the top hits, with the number key that opens it
Rectangle {
    id: root

    required property string name
    required property int number
    property bool current: false

    signal hovered(point position)
    signal clicked()

    implicitHeight: 88
    radius: Theme.panelRadius
    color: current ? Theme.accentDim : Theme.inset
    border.width: current ? 1 : 0
    border.color: Theme.accent

    RectangularShadow {
        anchors.fill: tile
        visible: root.current
        radius: tile.radius
        blur: 24
        color: Qt.alpha(Theme.accent, 0.6)
    }

    AppTile {
        id: tile
        x: 17
        anchors.verticalCenter: parent.verticalCenter
        name: root.name
        size: 48
    }

    BodyText {
        anchors.left: tile.right
        anchors.leftMargin: 14
        anchors.right: chip.left
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        font.pixelSize: 15
        font.weight: Font.DemiBold
        text: root.name
    }

    KeyChip {
        id: chip
        anchors.right: parent.right
        anchors.rightMargin: 17
        anchors.verticalCenter: parent.verticalCenter
        textColor: Theme.text
        text: root.number
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: mouse => root.hovered(Qt.point(mouse.x, mouse.y))
        onClicked: root.clicked()
    }
}
