import QtQuick
import qs

// A 0..1 slider: click or drag anywhere on it, or scroll in steps of 5%
Item {
    id: root

    property real value: 0

    readonly property real position: Math.max(0, Math.min(1, value))   // a sink can go past 100%
    readonly property int handleSize: 15

    signal moved(real value)

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 8
        radius: 4
        color: Theme.text

        Rectangle {
            width: handle.x + handle.width / 2
            height: parent.height
            radius: parent.radius
            color: Theme.accent
        }
    }

    Rectangle {
        id: handle
        anchors.verticalCenter: parent.verticalCenter
        x: root.position * (root.width - width)
        width: root.handleSize
        height: root.handleSize
        radius: width / 2
        color: Theme.accent
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        function seek(x) {
            root.moved(Math.max(0, Math.min(1, (x - root.handleSize / 2) / (width - root.handleSize))));
        }

        onPressed: mouse => seek(mouse.x)
        onPositionChanged: mouse => seek(mouse.x)

        onWheel: wheel => {
            const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
            root.moved(Math.max(0, Math.min(1, root.position + step)));
        }
    }
}
