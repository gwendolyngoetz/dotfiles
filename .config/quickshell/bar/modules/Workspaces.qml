pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import qs
import qs.bar

// sway workspaces on this output, followed by the binding mode when one is active
Module {
    id: root

    required property string screenName
    property string mode: "default"

    padding: 0   // the boxes start flush with the screen edge

    // "1:1" -> "1", "10:<icon>" -> "<icon>"
    function stripNumber(name) {
        const idx = name.indexOf(":");
        return idx >= 0 ? name.slice(idx + 1) : name;
    }

    Row {
        spacing: 0

        Repeater {
            // ScriptModel diffs the array so existing boxes are kept when the list changes,
            // instead of every delegate being torn down and rebuilt on each workspace event
            model: ScriptModel {
                values: I3.workspaces.values
                    .filter(ws => ws.monitor?.name === root.screenName)
                    .sort((a, b) => a.num - b.num)
            }

            delegate: Rectangle {
                id: item
                required property I3Workspace modelData

                height: root.height
                width: label.width + 2 * Config.workspacePadding * Config.spaceWidth
                color: modelData.focused ? Colors.borderPrimary
                     : modelData.urgent ? Colors.alert
                     : modelData.active ? Colors.backgroundAlt
                     : "transparent"

                Label {
                    id: label
                    anchors.centerIn: parent
                    // Workspace names mix digits and FA glyphs; rely on fontconfig fallback
                    text: root.stripNumber(item.modelData.name)
                }

                // on screen, but another output has the focus
                Rectangle {
                    visible: item.modelData.active && !item.modelData.focused && !item.modelData.urgent
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Config.lineSize
                    color: Colors.visibleLine
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: I3.dispatch("workspace number " + item.modelData.num)
                }
            }
        }

        // gap before the mode label
        Label { text: " " }

        // binding mode, shown while in one (e.g. resize)
        Rectangle {
            visible: root.mode !== "default"
            height: root.height
            width: modeLabel.width + 2 * Config.workspacePadding * Config.spaceWidth
            color: Colors.primary

            Label {
                id: modeLabel
                anchors.centerIn: parent
                text: root.mode
                color: "#000"
            }
        }
    }

    // Quickshell.I3 does not expose binding modes, so subscribe to them directly
    Process {
        id: modeWatcher
        command: ["swaymsg", "-t", "subscribe", "-m", "[\"mode\"]"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                try {
                    root.mode = JSON.parse(line).change;
                } catch (e) {}
            }
        }

        // swaymsg exits when sway restarts; resubscribe
        onExited: restart.start()
    }

    Timer {
        id: restart
        interval: 1000
        onTriggered: modeWatcher.running = true
    }
}
