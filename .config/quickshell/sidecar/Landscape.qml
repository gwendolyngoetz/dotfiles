pragma ComponentBehavior: Bound
import QtQuick
import qs
import qs.services

// The sidecar's background: a sky, the sun on its arc, and the mountain and lake along the bottom.
// The drawings are static; the sun moves with the minute and the shore lights with the workspaces.
Item {
    id: root

    // Sky coordinates count from the bottom: the drawings cover the lowest 490px
    readonly property real sunAngle: Math.PI * (1 - Weather.sunProgress)
    readonly property real arcRadius: 220
    readonly property real horizon: height - 260   // the arc's center, level with the mountain's foot
    readonly property real shore: height - 143     // where the lights are

    Rectangle {
        anchors.fill: parent

        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0C0D15" }
            GradientStop { position: 0.42; color: "#1E1F31" }
            GradientStop { position: 0.61; color: "#3F3B4E" }
            GradientStop { position: 0.71; color: "#5E5258" }
        }
    }

    component Drawing: Image {
        anchors.bottom: parent.bottom
        width: 480
        height: 490
        sourceSize: Qt.size(width, height)
    }

    Drawing { source: "arc.svg" }

    Image {
        visible: Weather.day
        x: 240 + root.arcRadius * Math.cos(root.sunAngle) - width / 2
        y: root.horizon - root.arcRadius * Math.sin(root.sunAngle) - height / 2
        width: 260
        height: 260
        sourceSize: Qt.size(width, height)
        source: "glow.svg"
    }

    Drawing { source: "landscape.svg" }

    Repeater {
        model: [...Config.leftWorkspaces, ...Config.rightWorkspaces]

        delegate: ShoreLight {
            required property int modelData
            required property int index

            x: 40.5 + 44 * index
            y: root.shore
            workspaceState: Workspaces.all[modelData].state
        }
    }
}
