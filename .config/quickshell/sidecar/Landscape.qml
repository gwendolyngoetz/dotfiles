pragma ComponentBehavior: Bound
import QtQuick
import qs
import qs.services

// The sidecar's background: a sky, the sun or the moon on its arc, and the mountain and lake along
// the bottom. The drawings are static; sun and moon move with the minute and the shore lights with
// the workspaces.
Item {
    id: root

    // Sky coordinates count from the bottom: the drawings cover the lowest 490px
    readonly property real arcRadius: 220
    readonly property real horizon: height - 260   // the arc's center, level with the mountain's foot
    readonly property real shore: height - 143     // where the lights are

    // where something is on the arc, from 0 at the left end to 1 at the right
    function arcX(progress) {
        return 240 - arcRadius * Math.cos(Math.PI * progress);
    }

    function arcY(progress) {
        return horizon - arcRadius * Math.sin(Math.PI * progress);
    }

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
        sourceSize: Qt.size(width * Theme.landscapeScale, height * Theme.landscapeScale)
    }

    Drawing { source: "arc.svg" }

    Image {
        visible: Weather.day
        x: root.arcX(Weather.sunProgress) - width / 2
        y: root.arcY(Weather.sunProgress) - height / 2
        width: 260
        height: 260
        sourceSize: Qt.size(width * Theme.landscapeScale, height * Theme.landscapeScale)
        source: "glow.svg"
    }

    Moon {
        visible: Weather.night
        x: root.arcX(Weather.nightProgress) - width / 2
        y: root.arcY(Weather.nightProgress) - height / 2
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
