import QtQuick
import qs
import qs.services
import qs.widgets

// Current conditions and the high / low of the next 12 hours; humidity, sunrise and sunset beside them
Card {
    id: root

    title: "Weather · " + Weather.city

    component Extreme: Column {
        property alias label: label.text
        property alias value: value.text
        property alias valueColor: value.color

        SmallLabel {
            id: label
            height: 22
        }

        NumberText {
            id: value
            height: 28
            font.pixelSize: 22
        }
    }

    component Detail: Item {
        property alias label: label.text
        property alias value: value.text

        width: parent.width
        height: 30

        SmallLabel {
            id: label
            anchors.verticalCenter: parent.verticalCenter
        }

        NumberText {
            id: value
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 17
        }
    }

    Item {
        width: parent.width
        height: 82

        BodyText {
            visible: !Weather.available
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.muted
            text: "No weather data"
        }

        Item {
            visible: Weather.available
            anchors.fill: parent

            StrokeIcon {
                id: icon
                x: 5
                anchors.verticalCenter: parent.verticalCenter
                name: Weather.icon
                size: 44
                strokeWidth: 1.5
                color: "#CFCDE0"
            }

            NumberText {
                id: temperature
                anchors.left: icon.right
                anchors.leftMargin: 24
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: 64
                font.letterSpacing: -0.03 * 64
                weight: Font.Medium
                text: Weather.temperature
            }

            Row {
                anchors.left: temperature.right
                anchors.leftMargin: 29
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -2
                spacing: 20

                Extreme {
                    label: "High"
                    value: Weather.high
                    valueColor: Theme.high
                }

                Extreme {
                    label: "Low"
                    value: Weather.low
                    valueColor: Theme.low
                }
            }

            Rectangle {
                id: divider
                x: 403
                width: 1
                height: parent.height
                color: Theme.panelBorder
            }

            Column {
                anchors.left: divider.right
                anchors.leftMargin: 20
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter

                Detail {
                    label: "Humidity"
                    value: Weather.humidity
                }

                Detail {
                    label: "Sunrise"
                    value: Weather.sunrise
                }

                Detail {
                    label: "Sunset"
                    value: Weather.sunset
                }
            }
        }
    }
}
