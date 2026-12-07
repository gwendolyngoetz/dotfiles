pragma ComponentBehavior: Bound
import QtQuick
import qs
import qs.services
import qs.widgets

// One workspace: a preview of its tiling, or just its number when it has no windows. A workspace
// that is on screen keeps its outlined tile even without windows, so the focus is always visible.
// Spotify's has its icon instead of the preview, and the outline only while on screen or urgent; right click
// opens the player if the rail has it.
Item {
    id: root

    required property var workspace   // an entry of Workspaces.all
    required property bool hasPlayer

    readonly property bool focused: workspace.state === "focused"
    readonly property bool urgent: workspace.state === "urgent"
    readonly property bool spotify: workspace.number === Config.spotifyWorkspace
    readonly property bool playerOpen: spotify && hasPlayer && Popovers.current === "spotify"
    readonly property bool tiled: workspace.state !== "empty" && !(spotify && workspace.state === "occupied")
    readonly property int inset: box.border.width + 3   // from the tile's edge to its panes

    // where the windows go, as [{ x, y, width, height }]
    readonly property var panes: spotify || workspace.layout === null ? []
        : place(workspace.layout, 0, 0, box.width - 2 * inset, box.height - 2 * inset)

    implicitWidth: 52
    implicitHeight: 38   // also for a bare number, so nothing moves when a workspace fills or gets the focus

    function place(node, x, y, width, height) {
        if (!node.parts) return [{ x, y, width, height }];

        const gap = 2;
        const room = (node.vertical ? height : width) - gap * (node.parts.length - 1);
        const panes = [];
        let offset = 0;

        for (const part of node.parts) {
            const size = Math.max(1, room * part.share);

            panes.push(...(node.vertical
                ? root.place(part.node, x, y + offset, width, size)
                : root.place(part.node, x + offset, y, size, height)));
            offset += size + gap;
        }

        return panes;
    }

    Rectangle {
        visible: root.playerOpen
        anchors.fill: parent
        radius: box.radius
        color: Theme.accentDim
    }

    Rectangle {
        id: box
        visible: root.tiled
        anchors.fill: parent
        radius: 7
        color: root.playerOpen ? "transparent"
            : root.focused ? Theme.tileFocused
            : root.urgent ? Theme.tileUrgent
            : Theme.tile
        border.width: root.focused || root.urgent ? 2 : 1
        border.color: root.urgent ? Theme.urgent
            : root.workspace.state === "occupied" ? Theme.tileBorder
            : Theme.accent

        Repeater {
            model: root.panes

            delegate: Rectangle {
                required property var modelData
                required property int index

                x: root.inset + modelData.x
                y: root.inset + modelData.y
                width: modelData.width
                height: modelData.height
                radius: Math.min(2, width / 2, height / 2)
                color: root.urgent ? Theme.tileUrgentPane
                    : !root.focused ? Theme.tilePane
                    : index === 0 ? Theme.accent
                    : Theme.tileFocusedPane
            }
        }
    }

    StrokeIcon {
        visible: root.spotify
        anchors.centerIn: parent
        name: "spotify"
        size: 22
        color: root.urgent ? Theme.urgent
            : root.focused || root.playerOpen ? Theme.accentLight
            : Theme.muted
    }

    BodyText {
        visible: root.panes.length === 0 && !root.spotify
        anchors.centerIn: parent
        color: root.focused || root.urgent ? Theme.text : Theme.label
        font.pixelSize: 11
        font.weight: Font.DemiBold
        text: root.workspace.number
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: root.spotify && root.hasPlayer ? Qt.LeftButton | Qt.RightButton : Qt.LeftButton

        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton) {
                Workspaces.focus(root.workspace.number);
                return;
            }

            Popovers.spotifyY = root.mapToItem(null, 0, 0).y;
            Popovers.toggle("spotify");
        }
    }
}
