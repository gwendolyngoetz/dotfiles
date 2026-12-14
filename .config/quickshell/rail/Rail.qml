pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.services
import qs.widgets

// The panel down the left edge: clock, the workspaces of its monitor, and the popover buttons.
// Without popovers it has no buttons, and the Spotify tile only switches to its workspace.
PanelWindow {
    id: rail

    property bool hasPopovers: true
    property bool showLeft: true    // the left monitor's workspaces
    property bool showRight: true   // the right monitor's workspaces

    anchors {
        top: true
        bottom: true
        left: true
    }

    implicitWidth: Theme.railWidth
    exclusiveZone: Theme.railWidth + Theme.windowGap
    color: Theme.rail
    WlrLayershell.namespace: "quickshell:rail"

    component Divider: Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 36
        height: 1
        color: Theme.divider
    }

    component RailButton: IconButton {
        required property string popover

        readonly property bool open: Popovers.current === popover

        anchors.horizontalCenter: parent.horizontalCenter
        iconColor: open ? Theme.accentLight : Theme.text
        background: open ? Theme.accentDim : "transparent"
        hoverBackground: open ? Theme.accentDim : Theme.inset
        onClicked: Popovers.toggle(popover)
    }

    // workspace tiles under the name of their monitor
    component WorkspaceGroup: Column {
        id: group

        required property string title
        required property var numbers
        required property bool hasPlayer   // right click on the Spotify tile opens it

        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 7

        SmallLabel {
            anchors.horizontalCenter: parent.horizontalCenter
            height: 14
            text: group.title
        }

        Repeater {
            model: ScriptModel { values: group.numbers }

            delegate: WorkspaceTile {
                required property int modelData

                anchors.horizontalCenter: parent?.horizontalCenter   // no parent while being removed
                workspace: Workspaces.all[modelData]
                hasPlayer: group.hasPlayer
            }
        }
    }

    Rectangle {
        anchors.right: parent.right
        width: 1
        height: parent.height
        color: Theme.railBorder
    }

    // the border is part of the 72px; everything else is centered on all of it
    Item {
        id: clock
        width: parent.width
        height: 117

        NumberText {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 30
            font.pixelSize: 22
            text: Time.hourMinute
        }

        SmallLabel {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 49
            text: Time.amPm
        }

        BodyText {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 64
            color: Theme.muted
            font.pixelSize: 12
            font.weight: Font.Medium
            horizontalAlignment: Text.AlignHCenter
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            text: Qt.formatDate(Time.now, "ddd\nMMM d")
        }
    }

    Divider {
        id: clockDivider
        anchors.top: clock.bottom
    }

    Column {
        anchors.top: clockDivider.bottom
        anchors.topMargin: 13
        width: parent.width
        spacing: 11

        WorkspaceGroup {
            visible: rail.showLeft
            title: "Left"
            numbers: Config.leftWorkspaces
            hasPlayer: rail.hasPopovers
        }

        Divider { visible: rail.showLeft && rail.showRight }

        WorkspaceGroup {
            visible: rail.showRight
            title: "Right"
            numbers: Workspaces.railRight
            hasPlayer: rail.hasPopovers
        }
    }

    Column {
        visible: rail.hasPopovers
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.railButtonMargin
        spacing: Theme.railButtonSpacing

        RailButton {
            popover: "vault"
            icon: "key"
        }

        RailButton {
            popover: "volume"
            icon: Audio.muted ? "volume-off" : "volume"

            // left clicks fall through to the button
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton

                onClicked: {
                    Popovers.close();
                    Quickshell.execDetached(["pavucontrol", "-t", "4"]);
                }

                onWheel: wheel => {
                    if (wheel.angleDelta.y !== 0) Audio.changeVolume(wheel.angleDelta.y > 0 ? 0.05 : -0.05);
                }
            }
        }

        RailButton {
            popover: "controls"
            icon: "sliders"
        }

        RailButton {
            popover: "tray"
            icon: "inbox"
        }
    }
}
