pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.services
import qs.widgets

// The panel down the right edge of the secondary monitor: date, weather and system cards in the
// sky of a drawn landscape
PanelWindow {
    id: sidecar

    anchors {
        top: true
        bottom: true
        right: true
    }

    implicitWidth: Theme.sidecarWidth
    exclusiveZone: Theme.sidecarWidth + Theme.windowGap
    color: "#0C0D15"
    WlrLayershell.namespace: "quickshell:sidecar"

    Item {
        width: sidecar.width / scale
        height: sidecar.height / scale
        scale: Theme.sidecarScale
        transformOrigin: Item.TopLeft

        Landscape {
            anchors.fill: parent
            anchors.leftMargin: 1
        }

        Item {
            id: header
            x: 25
            y: 28
            width: parent.width - x - 23
            height: 67

            SmallLabel {
                x: 4
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: 24
                color: Theme.muted
                text: Qt.formatDate(Time.now, "dddd")
            }

            BodyText {
                id: date
                x: 4
                anchors.baseline: parent.top
                anchors.baselineOffset: 56
                font.pixelSize: 22
                font.weight: Font.DemiBold
                text: Qt.formatDate(Time.now, "MMMM d")
            }

            NumberText {
                anchors.right: amPm.left
                anchors.rightMargin: 6
                anchors.baseline: date.baseline
                font.pixelSize: 72
                weight: Font.Medium
                font.letterSpacing: -0.03 * 72
                text: Time.hourMinute
            }

            SmallLabel {
                id: amPm
                anchors.right: parent.right
                anchors.rightMargin: 3
                anchors.baseline: date.baseline
                text: Time.amPm
            }
        }

        Column {
            anchors.top: header.bottom
            anchors.topMargin: 14
            x: header.x
            width: header.width
            spacing: 14

            WeekCard { width: parent.width }
            WeatherCard { width: parent.width }
            SystemCard { width: parent.width }
        }
    }

    Rectangle {
        width: 1
        height: parent.height
        color: Theme.railBorder
    }
}
