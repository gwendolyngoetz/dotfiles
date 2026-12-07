import QtQuick
import qs

// A light on the shore standing for one workspace, with its reflection on the water.
// The item has no size; its position is the light's center.
Item {
    id: root

    required property string workspaceState   // focused | urgent | visible | occupied | empty

    readonly property bool focused: workspaceState === "focused"
    readonly property bool urgent: workspaceState === "urgent"
    readonly property bool bright: focused || urgent
    readonly property bool empty: workspaceState === "empty"

    component Dot: Rectangle {
        property real diameter

        x: -diameter / 2
        y: -diameter / 2
        width: diameter
        height: diameter
        radius: diameter / 2
    }

    // the glow of the focused light or an urgent one, or the ring around the other monitor's workspace
    Dot {
        visible: root.bright || root.workspaceState === "visible"
        diameter: root.bright ? 22 : 13
        color: root.bright ? Qt.alpha(root.urgent ? Theme.urgent : Theme.accent, root.urgent ? 0.35 : 0.5) : "transparent"
        border.width: root.bright ? 0 : 1.5
        border.color: Theme.accentText
    }

    Dot {
        diameter: root.bright ? 10 : root.empty ? 3 : 5
        color: root.urgent ? Theme.urgent : root.focused ? "#B8ACEF" : root.empty ? "#4A475C" : "#CFCDE0"
    }

    Rectangle {
        id: reflection
        visible: !root.empty
        x: -width / 2
        y: 11
        width: root.bright ? 3 : 1.5
        height: root.bright ? 70 : root.workspaceState === "visible" ? 44 : 34

        readonly property color light: root.urgent ? Theme.urgent : "#ECEBF5"

        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(reflection.light, root.bright ? 0.6 : 0.4) }
            GradientStop { position: 1; color: Qt.alpha(reflection.light, 0) }
        }
    }
}
