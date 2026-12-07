import QtQuick
import qs
import qs.services
import qs.widgets

// The Controls popover's stats plus the air quality index
Card {
    id: root

    title: "System"

    Row {
        id: tiles

        readonly property real tileWidth: (width - 4 * spacing) / 5

        width: parent.width
        spacing: 6

        StatTile {
            width: tiles.tileWidth
            label: "CPU"
            value: SystemStats.percent(SystemStats.cpu)
        }

        StatTile {
            width: tiles.tileWidth
            label: "Mem"
            value: SystemStats.percent(SystemStats.memory)
        }

        StatTile {
            width: tiles.tileWidth
            label: "Disk"
            value: SystemStats.percent(SystemStats.disk)
        }

        StatTile {
            width: tiles.tileWidth
            label: "Temp"
            value: SystemStats.degrees(SystemStats.temperature)
        }

        StatTile {
            width: tiles.tileWidth
            label: "Air"
            value: AirQuality.aqi < 0 ? "–" : AirQuality.aqi
            valueColor: AirQuality.good ? Theme.good : Theme.text
        }
    }
}
