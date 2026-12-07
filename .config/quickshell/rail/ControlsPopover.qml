pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs
import qs.services
import qs.widgets

// Volume, network address, system stats and the power actions
Popover {
    id: root

    readonly property PwNodeAudio audio: Pipewire.defaultAudioSink?.audio ?? null
    readonly property bool muted: audio?.muted ?? false

    title: "Controls"
    shortcut: "Super C"
    contentSpacing: 14
    implicitWidth: 330

    // bind the sink so its volume and mute properties are populated
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    Column {
        width: parent.width
        spacing: 5
        enabled: root.audio !== null

        Item {
            width: parent.width
            height: 20

            SmallLabel {
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 1
                text: "Volume"
            }

            NumberText {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: root.audio === null ? "–"
                    : root.muted ? "Muted"
                    : Math.round(root.audio.volume * 100) + "%"
            }
        }

        Item {
            width: parent.width
            height: Theme.buttonSize

            IconButton {
                id: mute
                icon: root.muted ? "volume-off" : "volume"
                iconColor: root.muted ? Theme.dangerText : Theme.text
                background: root.muted ? Theme.danger : Theme.inset
                hoverBackground: root.muted ? Theme.danger : Theme.selected
                onClicked: root.audio.muted = !root.audio.muted
            }

            VolumeSlider {
                anchors.left: mute.right
                anchors.leftMargin: 13
                anchors.right: parent.right
                anchors.rightMargin: 3
                height: parent.height
                opacity: root.muted ? 0.4 : 1
                value: root.audio?.volume ?? 0

                onMoved: value => {
                    root.audio.muted = false;
                    root.audio.volume = value;
                }
            }
        }
    }

    Rectangle {
        width: parent.width
        height: 41
        color: Theme.inset
        radius: Theme.insetRadius

        SmallLabel {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: "Network"
        }

        BodyText {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            font.family: Theme.monoFont
            text: network.address || "Offline"
        }
    }

    Row {
        id: stats

        readonly property real tileWidth: (width - 3 * spacing) / 4

        width: parent.width
        spacing: 6

        StatTile {
            width: stats.tileWidth
            label: "CPU"
            value: SystemStats.percent(SystemStats.cpu)
        }

        StatTile {
            width: stats.tileWidth
            label: "Mem"
            value: SystemStats.percent(SystemStats.memory)
        }

        StatTile {
            width: stats.tileWidth
            label: "Disk"
            value: SystemStats.percent(SystemStats.disk)
        }

        StatTile {
            width: stats.tileWidth
            label: "Temp"
            value: SystemStats.degrees(SystemStats.temperature)
        }
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.divider
    }

    PowerRow { width: parent.width }

    // IPv4 address of the wired interface, re-read while the popover is open. ETHERNET_INT in the
    // environment names the interface; otherwise it is the first e* one that is up.
    Process {
        id: network

        property string address: ""

        command: ["bash", "-c", `
            dev=\${ETHERNET_INT:-$(ip -o link show up | awk -F': ' '$2 ~ /^e/ {sub(/@.*/, "", $2); print $2; exit}')}
            [ -n "$dev" ] && ip -4 -o addr show dev "$dev" up 2>/dev/null | awk '{sub(/\\/.*/, "", $4); print $4; exit}'
        `]

        stdout: StdioCollector {
            id: networkOut
            onStreamFinished: network.address = networkOut.text.trim()
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: network.running = true
    }
}
