import QtQuick
import qs
import qs.services
import qs.widgets

// Current conditions, the high / low of the next 12 hours, humidity and daylight hours
Card {
    id: root

    title: "Weather · " + Weather.city
    titleSpacing: 8
    bottomPadding: 12

    component Detail: Item {
        id: detail

        property alias label: label.text
        property alias value: value.text

        width: 116
        height: 21

        SmallLabel {
            id: label
            anchors.verticalCenter: parent.verticalCenter
        }

        NumberText {
            id: value
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 13
        }
    }

    Item {
        width: parent.width
        height: 47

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
                anchors.verticalCenter: parent.verticalCenter
                name: Weather.icon
                size: 30
                renderScale: Theme.sidecarScale
                strokeWidth: 1.5
                color: Theme.text
            }

            NumberText {
                id: temperature
                anchors.left: icon.right
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: 40
                weight: Font.Medium
                text: Weather.temperature
            }

            Column {
                anchors.left: temperature.right
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter

                BodyText {
                    height: 18
                    text: Weather.condition
                }

                Row {
                    spacing: 4

                    NumberText {
                        height: 18
                        color: Theme.high
                        font.pixelSize: 13
                        text: "H " + Weather.high
                    }

                    NumberText {
                        height: 18
                        color: Theme.low
                        font.pixelSize: 13
                        text: "L " + Weather.low
                    }
                }
            }

            Column {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter

                Detail {
                    label: "Humid"
                    value: Weather.humidity
                }

                Detail {
                    label: "Sun"
                    value: Weather.sunHours
                }
            }
        }
    }
}
