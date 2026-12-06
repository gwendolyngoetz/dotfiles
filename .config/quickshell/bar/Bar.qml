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
        spacing: 0

        Cpu {}
        Memory {}
        Filesystem {}
        Temperature {}
        Weather {}
        AirQuality {}
        Eth {}
        Tray {}
        Otp {}
        Volume {}
        ShutdownMenu {}
    }
}
