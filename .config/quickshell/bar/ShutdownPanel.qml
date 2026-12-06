pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs

// Panel that slides down from a bar module and lists the session actions (logout, sleep,
// reboot, shutdown). Picking one closes the panel and runs its command detached; the ones
// that end the session ask for a second click on the same row first.
// The window chrome — frame, slide animation, hover-close — lives in SlidePanel.
SlidePanel {
    id: root

    property int rowHeight: Config.barHeight
    property int rowPadding: 10

    property int confirmTime: 3000   // ms to confirm in
    property int confirmDelay: 400   // ms before the second click counts, so a double click does not confirm

    property string armed: ""   // label of the row waiting for its second click

    // { icon, label, command, confirm } rows, or { separator: true } for a divider line; a row
    // with `confirm` needs a second click and shows that label while waiting for it
    property var entries: [
        { icon: "", label: "Logout",   command: ["swaymsg", "exit"], confirm: "Confirm logout" },   // sign-out-alt
        { icon: "", label: "Sleep",    command: ["systemctl", "suspend"] },                         // bed
        { separator: true },
        { icon: "", label: "Reboot",   command: ["reboot"], confirm: "Confirm reboot" },            // sync-alt
        { icon: "", label: "Shutdown", command: ["poweroff"], confirm: "Confirm shutdown" }         // power-off
    ]

    minWidth: 190   // fits the longest confirm label, so arming a row does not resize the panel

    onOpenChanged: armed = ""

    function pick(entry) {
        if (entry.confirm && root.armed !== entry.label) {
            root.armed = entry.label;
            disarm.restart();
            guard.restart();
            return;
        }

        if (entry.confirm && guard.running) return;

        root.hide();
        Quickshell.execDetached(entry.command);
    }

    Timer {
        id: disarm
        interval: root.confirmTime
        onTriggered: root.armed = ""
    }

    Timer {
        id: guard
        interval: root.confirmDelay
    }

    ColumnLayout {
        id: column
        anchors.fill: parent
        spacing: 0

        Repeater {
            model: ScriptModel { values: root.entries }

            delegate: Rectangle {
                id: row
                required property var modelData

                readonly property bool separator: modelData.separator === true
                readonly property bool armed: !separator && root.armed === modelData.label

                Layout.fillWidth: true
                Layout.preferredHeight: separator ? Config.lineSize * 2 : root.rowHeight
                implicitWidth: separator ? 0 : content.implicitWidth + 2 * root.rowPadding
                color: !separator && rowArea.containsMouse ? Colors.hover : "transparent"

                Rectangle {
                    visible: row.separator
                    anchors.centerIn: parent
                    width: parent.width - 2 * root.rowPadding
                    height: 1
                    color: Colors.foregroundAlt
                }

                Row {
                    id: content
                    visible: !row.separator
                    anchors.verticalCenter: parent.verticalCenter
                    x: root.rowPadding
                    spacing: Config.spaceWidth

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        // glyphs differ in width; a fixed icon column keeps the labels aligned
                        width: Config.iconPixelSize * 1.5
                        horizontalAlignment: Text.AlignHCenter
                        iconStyle: "solid"
                        color: row.armed ? Colors.alert : Colors.foreground
                        text: row.modelData.icon ?? ""
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: (row.armed ? row.modelData.confirm : row.modelData.label) ?? ""
                    }
                }

                // time left to confirm
                Rectangle {
                    visible: row.armed
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    height: Config.lineSize
                    color: Colors.alert

                    NumberAnimation on width {
                        running: row.armed
                        from: row.width
                        to: 0
                        duration: root.confirmTime
                    }
                }

                MouseArea {
                    id: rowArea
                    anchors.fill: parent
                    enabled: !row.separator
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: root.pick(row.modelData)
                }
            }
        }
    }
}
