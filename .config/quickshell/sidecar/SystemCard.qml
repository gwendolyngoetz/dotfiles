import QtQuick
import qs
import qs.services
import qs.widgets

// System stats with a bar each, and the air quality index with its category
Card {
    id: root

    title: "System"

    component Tile: Rectangle {
        id: tile

        property alias label: label.text
        property alias value: value.text
        property alias valueColor: value.color
        property color barColor: Theme.accent
        property int percentage: -1   // how far the bar is filled
        property string note: ""      // text in place of the bar

        width: (tiles.width - 4 * tiles.spacing) / 5
        height: 88
        radius: Theme.insetRadius
        color: Theme.inset

        SmallLabel {
            id: label
            x: 14
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 19
        }

        NumberText {
            id: value
            x: 14
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 48
            font.pixelSize: 22
        }

        Rectangle {
            visible: tile.note === ""
            x: 14
            y: 70
            width: parent.width - 2 * x
            height: 4
            radius: 2
            color: Theme.track

            Rectangle {
                width: parent.width * Math.max(0, Math.min(100, tile.percentage)) / 100
                height: parent.height
                radius: Math.min(2, width / 2)
                color: tile.barColor
            }
        }

        BodyText {
            visible: tile.note !== ""
            x: 14
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 72
            color: value.color
            font.pixelSize: 12
            text: tile.note
        }
    }

    Row {
        id: tiles
        width: parent.width
        spacing: 8

        Tile {
            label: "CPU"
            value: SystemStats.percent(SystemStats.cpu)
            percentage: SystemStats.cpu
            barColor: Theme.good
        }

        Tile {
            label: "Memory"
            value: SystemStats.percent(SystemStats.memory)
            percentage: SystemStats.memory
        }

        Tile {
            label: "Disk"
            value: SystemStats.percent(SystemStats.disk)
            percentage: SystemStats.disk
            barColor: Theme.accentText
        }

        // the bar spans 0 to 100 °C
        Tile {
            label: "Temp"
            value: SystemStats.degrees(SystemStats.temperature)
            percentage: SystemStats.temperature
            barColor: Theme.high
        }

        Tile {
            label: "Air"
            value: AirQuality.aqi < 0 ? "–" : AirQuality.aqi
            valueColor: AirQuality.good ? Theme.good : Theme.text
            note: AirQuality.category
        }
    }
}
