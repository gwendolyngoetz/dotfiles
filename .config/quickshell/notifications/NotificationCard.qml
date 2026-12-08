import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs
import qs.notifications
import qs.widgets

// One notification: the app's letters, its name, the title and the body. The ring around the close
// button is the time left, the line along the bottom the `value` hint. Critical ones are red and have buttons.
// Left click dismisses, middle click opens, right click dismisses everything.
Item {
    id: root

    required property NotificationEntry entry
    required property int earlier   // older notifications of the same app waiting behind this one

    signal closeAll()

    readonly property Notification notification: entry?.notification ?? null
    readonly property bool critical: entry?.critical ?? false
    readonly property string appName: notification?.appName ?? ""

    // what "open" does: the default action, or the only one
    readonly property NotificationAction openAction: {
        const actions = root.notification?.actions ?? [];
        return actions.find(a => a.identifier === "default") ?? (actions.length === 1 ? actions[0] : null);
    }

    // the `value` hint in percent, or -1
    readonly property int progress: notification?.hints?.value ?? -1

    readonly property color borderColor: critical ? Theme.alert : Theme.toastBorder

    function open() {
        const n = root.notification;
        const closes = root.openAction !== null && !n.resident;   // invoke() dismisses all but resident ones

        root.openAction?.invoke();
        if (!closes) n.dismiss();
    }

    implicitWidth: NotificationConfig.width
    implicitHeight: column.y + column.height + 15

    RectangularShadow {
        anchors.fill: surface
        radius: surface.radius
        offset.y: 10
        blur: 30
        color: Qt.rgba(0, 0, 0, 0.5)
    }

    ClippingRectangle {
        id: surface
        anchors.fill: parent
        radius: Theme.panelRadius
        color: root.critical ? Theme.alertSurface : Theme.toast
        border.width: 1
        border.color: root.borderColor

        Rectangle {
            visible: root.progress >= 0
            anchors.bottom: parent.bottom
            width: parent.width
            height: 2
            color: root.critical ? Theme.danger : Theme.railBorder

            Rectangle {
                width: parent.width * Math.min(100, root.progress) / 100
                height: parent.height
                color: root.critical ? Theme.dangerText : Theme.accentLight   // brighter than the border below it
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) root.closeAll();
            else if (mouse.button === Qt.MiddleButton) root.open();
            else root.notification.dismiss();
        }
    }

    AppTile {
        id: tile

        readonly property var override: NotificationConfig.rule(root.appName).tile

        x: 17
        y: 15
        size: 36
        name: root.appName
        letters: NotificationConfig.letters(root.appName)
        color: override ?? Theme.appTiles[hash % Theme.appTiles.length]
    }

    Column {
        id: column
        anchors.left: tile.right
        anchors.leftMargin: 14
        anchors.right: parent.right
        anchors.rightMargin: 17
        y: 15
        spacing: 4

        Item {
            id: header
            width: parent.width
            height: app.height

            SmallLabel {
                id: app
                anchors.left: parent.left
                anchors.right: badges.left
                anchors.rightMargin: 12
                color: root.critical ? Theme.dangerText : Theme.muted
                lineHeight: 14
                lineHeightMode: Text.FixedHeight
                elide: Text.ElideRight
                text: root.appName
            }

            Row {
                id: badges
                anchors.right: parent.right
                anchors.rightMargin: 40   // the close button
                anchors.verticalCenter: parent.verticalCenter
                spacing: 16

                Rectangle {
                    visible: root.critical
                    anchors.verticalCenter: parent.verticalCenter
                    width: urgent.implicitWidth + 16
                    height: 18
                    radius: 5
                    color: Theme.alert

                    SmallLabel {
                        id: urgent
                        anchors.centerIn: parent
                        color: Theme.alertSurface
                        font.weight: Font.Bold
                        font.letterSpacing: 0.04 * 11
                        text: "Urgent"
                    }
                }

                Rectangle {
                    visible: root.earlier > 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: more.implicitWidth + 18
                    height: 20
                    radius: height / 2
                    color: Theme.toastRaised

                    BodyText {
                        id: more
                        anchors.centerIn: parent
                        font.pixelSize: 11
                        text: `+${root.earlier} earlier`
                    }
                }

                BodyText {
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.muted
                    font.pixelSize: 12
                    text: root.entry?.age ?? ""
                }
            }
        }

        BodyText {
            visible: text !== ""
            width: parent.width
            font.pixelSize: 15
            font.weight: Font.DemiBold
            lineHeight: 20
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.Wrap
            maximumLineCount: NotificationConfig.maxTitleLines
            elide: Text.ElideRight
            text: root.notification?.summary ?? ""
        }

        BodyText {
            visible: text !== ""
            width: parent.width
            color: Theme.text
            linkColor: Theme.accentLight
            lineHeight: 18
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.Wrap
            maximumLineCount: NotificationConfig.maxBodyLines
            elide: Text.ElideRight
            textFormat: Text.StyledText
            text: (root.notification?.body ?? "").trim().replace(/\n/g, "<br>")
        }

        Item {
            visible: root.critical
            width: parent.width
            height: buttons.y + buttons.height

            Row {
                id: buttons
                y: 4
                spacing: 6

                TextButton {
                    visible: root.openAction !== null
                    background: Theme.danger
                    hoverBackground: Qt.lighter(Theme.danger, 1.2)
                    textColor: Theme.dangerText
                    textWeight: Font.DemiBold
                    text: "Open"
                    onClicked: root.open()
                }

                TextButton {
                    text: `Snooze ${NotificationConfig.snoozeMinutes}m`
                    onClicked: root.entry.snooze()
                }
            }
        }
    }

    IconButton {
        anchors.right: parent.right
        anchors.rightMargin: 9   // the icon ends where the text does
        y: column.y + (header.height - height) / 2   // centered on the app name and age
        width: 32
        height: 32
        radius: width / 2
        icon: "close"
        iconSize: 16
        iconColor: Theme.muted
        background: "transparent"
        hoverBackground: root.critical ? Theme.danger : Theme.toastRaised
        onClicked: root.notification.dismiss()

        // the time left, running out counterclockwise
        Shape {
            visible: (root.entry?.timeout ?? 0) > 0
            anchors.centerIn: parent
            width: 26
            height: 26
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: "transparent"
                strokeColor: root.critical ? Theme.danger : Theme.track
                strokeWidth: 2

                PathAngleArc {
                    centerX: 13
                    centerY: 13
                    radiusX: 12
                    radiusY: 12
                    startAngle: 0
                    sweepAngle: 360
                }
            }

            ShapePath {
                fillColor: "transparent"
                strokeColor: root.borderColor
                strokeWidth: 2
                capStyle: ShapePath.FlatCap

                PathAngleArc {
                    centerX: 13
                    centerY: 13
                    radiusX: 12
                    radiusY: 12
                    startAngle: -90
                    sweepAngle: 360 * (root.entry?.timeLeft ?? 0)
                }
            }
        }
    }
}
