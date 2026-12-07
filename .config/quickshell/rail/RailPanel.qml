pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import qs

// The surface of the rail's popovers. It grows out of the rail: same color, no border on the left,
// and a curve into the rail's own border above and below. Its left edge lies on that border.
Item {
    id: root

    readonly property real joint: 14    // radius of the curves into the rail
    readonly property real corner: 12   // radius of the two outer corners

    default property alias content: slot.data

    // A soft shadow, as a stack of faint outlines. It falls to the right; the rail clips the rest.
    Repeater {
        model: 14

        delegate: Rectangle {
            required property int index

            readonly property real spread: 2 * (index + 1)

            x: -spread
            y: 6 - spread
            width: root.width + 2 * spread
            height: root.height + 2 * spread
            radius: root.corner + spread
            color: Qt.rgba(0, 0, 0, 0.03)
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        // the surface, covering the rail's border between the curves
        ShapePath {
            fillColor: Theme.rail
            strokeColor: "transparent"
            strokeWidth: -1

            PathSvg {
                path: `M0 ${-root.joint}H.5${root.outline}H0z`
            }
        }

        // its border, which continues the rail's
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.railBorder
            strokeWidth: 1

            PathSvg {
                path: `M.5 ${-root.joint}${root.outline}`
            }
        }
    }

    // from the upper curve around to the lower one, through the middle of the border's pixels
    readonly property string outline: {
        const j = joint;
        const c = corner;
        const right = width - 0.5;
        const bottom = height - 0.5;

        return `A${j} ${j + 0.5} 0 0 0 ${j + 0.5} .5H${right - c}A${c} ${c} 0 0 1 ${right} ${0.5 + c}`
            + `V${bottom - c}A${c} ${c} 0 0 1 ${right - c} ${bottom}H${j + 0.5}A${j} ${j + 0.5} 0 0 0 .5 ${height + j}`;
    }

    // clicks on the panel must not reach the layer behind it, which closes the popover
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    Item {
        id: slot
        anchors.fill: parent
    }
}
