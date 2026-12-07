import QtQuick
import qs
import qs.widgets

// Progress through a track, with the elapsed and total time below. If it is seekable, hovering
// turns the line into a scrubber that shows the time under the pointer; click or drag to seek.
Item {
    id: root

    property real position: 0   // seconds
    property real length: 0
    property bool seekable: false

    readonly property bool engaged: seekable && (area.containsMouse || area.pressed)

    // follows the pointer while dragging, playback otherwise
    readonly property real shownPosition: area.pressed ? area.target : Math.max(0, Math.min(length, position))
    readonly property real fraction: length > 0 ? shownPosition / length : 0

    signal seeked(real position)

    implicitHeight: 30

    // 83 -> "1:23", 3753 -> "1:02:33"
    function formatTime(seconds) {
        const t = Math.max(0, Math.floor(seconds));
        const h = Math.floor(t / 3600);
        const m = Math.floor(t / 60) % 60;
        const s = String(t % 60).padStart(2, "0");

        return h > 0 ? `${h}:${String(m).padStart(2, "0")}:${s}` : `${m}:${s}`;
    }

    component TimeText: NumberText {
        anchors.bottom: parent.bottom
        color: Theme.muted
        font.pixelSize: 12
        weight: Font.Medium
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 6
        width: parent.width
        height: root.engaged ? 6 : 4
        radius: height / 2
        color: Theme.tilePane

        Behavior on height { NumberAnimation { duration: 100 } }

        Rectangle {
            width: parent.width * root.fraction
            height: parent.height
            radius: parent.radius
            color: Theme.accentText
        }
    }

    Rectangle {
        anchors.verticalCenter: track.verticalCenter
        x: root.fraction * (root.width - width)
        width: 12
        height: 12
        radius: 6
        color: Theme.text
        opacity: root.engaged ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 100 } }
    }

    TimeText {
        anchors.left: parent.left
        text: root.formatTime(root.shownPosition)
    }

    TimeText {
        anchors.right: parent.right
        text: root.formatTime(root.length)
    }

    // where a click would land
    Rectangle {
        anchors.bottom: track.top
        anchors.bottomMargin: 8
        x: Math.max(0, Math.min(root.width - width, area.mouseX - width / 2))
        visible: root.engaged
        width: pointerTime.implicitWidth + 12
        height: 20
        radius: 6
        color: Theme.selected

        NumberText {
            id: pointerTime
            anchors.centerIn: parent
            font.pixelSize: 12
            weight: Font.Medium
            text: root.formatTime(area.target)
        }
    }

    MouseArea {
        id: area

        readonly property real target: Math.max(0, Math.min(1, mouseX / width)) * root.length

        width: parent.width
        y: -8
        height: 28
        enabled: root.seekable
        hoverEnabled: true
        cursorShape: root.seekable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onReleased: root.seeked(target)
    }
}
