import QtQuick
import qs

// A light on the shore standing for one workspace, with its reflection on the water.
// The item has no size; its position is the light's center.
Item {
    id: root

    required property string workspaceState   // focused | visible | occupied | empty

    readonly property bool focused: workspaceState === "focused"
    readonly property bool empty: workspaceState === "empty"

    component Dot: Rectangle {
        property real diameter

        x: -diameter / 2
        y: -diameter / 2
        width: diameter
        height: diameter
        radius: diameter / 2
    }

    // the focused light's glow, or the ring around the other monitor's workspace
    Dot {
        visible: root.focused || root.workspaceState === "visible"
        diameter: root.focused ? 22 : 13
        color: root.focused ? Qt.alpha(Theme.accent, 0.5) : "transparent"
        border.width: root.focused ? 0 : 1.5
        border.color: Theme.accentText
    }

    Dot {
        diameter: root.focused ? 10 : root.empty ? 3 : 5
        color: root.focused ? "#B8ACEF" : root.empty ? "#4A475C" : "#CFCDE0"
    }

    Rectangle {
        visible: !root.empty
        x: -width / 2
        y: 11
        width: root.focused ? 3 : 1.5
        height: root.focused ? 70 : root.workspaceState === "visible" ? 44 : 34

        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha("#ECEBF5", root.focused ? 0.6 : 0.4) }
            GradientStop { position: 1; color: Qt.alpha("#ECEBF5", 0) }
        }
    }
}
