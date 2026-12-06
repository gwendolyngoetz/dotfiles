import QtQuick
import Quickshell
import qs
import qs.bar.modules

// Top bar: workspaces and spotify on the left, date and time centered, system modules on the right.
PanelWindow {
    id: bar

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: Config.barHeight
    exclusiveZone: Config.barHeight + Config.wmMargin
    color: Colors.background

    Row {
        anchors.left: parent.left
        height: parent.height
        spacing: 0

        Workspaces { screenName: bar.screen.name }
        Spotify {}
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        height: parent.height
        spacing: 0

        DateModule {}
        TimeModule {}
    }

    Row {
        anchors.right: parent.right
        height: parent.height
        spacing: Config.groupGap

        // hardware
        Row {
            height: parent.height

            Cpu {}
            Memory {}
            Filesystem {}
            Temperature {}
        }

        // outside
        Row {
            height: parent.height

            Weather {}
            AirQuality {}
        }

        Eth {}

        // actions: touching square cells, the last one flush with the screen edge
        Row {
            height: parent.height

            Tray {}
            Otp {}
            Volume {}
            ShutdownMenu {}
        }
    }
}
