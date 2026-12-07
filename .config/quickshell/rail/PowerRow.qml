pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs
import qs.services
import qs.widgets

// The session actions. Picking one replaces the row with "X now?", Cancel and the action itself.
Item {
    id: root

    readonly property var actions: [
        { label: "Lock",     icon: "lock",   command: ["swaylock", "-f", "-c", "0C0D15"] },
        { label: "Logout",   icon: "logout", command: ["swaymsg", "exit"] },
        { label: "Sleep",    icon: "moon",   command: ["systemctl", "suspend"] },
        { label: "Reboot",   icon: "reboot", command: ["reboot"] },
        { label: "Shutdown", icon: "power",  command: ["poweroff"], danger: true },
    ]

    property var pending: null   // the action waiting for its confirmation

    implicitHeight: Theme.buttonSize

    function ask(action) {
        root.pending = action;
        guard.restart();
    }

    function confirm() {
        if (guard.running) return;

        const command = root.pending.command;
        Popovers.close();
        Quickshell.execDetached(command);
    }

    // the confirm button appears under the pointer; keep a double click from confirming
    Timer {
        id: guard
        interval: 400
    }

    component TextButton: Rectangle {
        id: button

        property alias text: label.text
        property alias textColor: label.color

        signal clicked()

        width: label.implicitWidth + 28
        height: Theme.buttonSize
        radius: Theme.insetRadius
        color: Theme.inset

        BodyText {
            id: label
            anchors.centerIn: parent
            font.weight: Font.DemiBold
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    Row {
        id: buttons
        visible: root.pending === null
        spacing: 6

        Repeater {
            model: root.actions

            delegate: IconButton {
                required property var modelData

                readonly property bool danger: modelData.danger === true

                width: (root.width - (root.actions.length - 1) * buttons.spacing) / root.actions.length
                icon: modelData.icon
                iconColor: danger ? Theme.dangerText : Theme.text
                background: danger ? Theme.danger : Theme.inset
                hoverBackground: danger ? Qt.lighter(Theme.danger, 1.2) : Theme.selected
                onClicked: root.ask(modelData)
            }
        }
    }

    Item {
        visible: root.pending !== null
        anchors.fill: parent

        BodyText {
            anchors.verticalCenter: parent.verticalCenter
            font.weight: Font.DemiBold
            text: `${root.pending?.label ?? ""} now?`
        }

        Row {
            anchors.right: parent.right
            spacing: 6

            TextButton {
                text: "Cancel"
                textColor: Theme.muted
                onClicked: root.pending = null
            }

            TextButton {
                text: root.pending?.label ?? ""
                textColor: root.pending?.danger ? Theme.dangerText : Theme.text
                color: root.pending?.danger ? Theme.danger : Theme.accent
                onClicked: root.confirm()
            }
        }
    }
}
