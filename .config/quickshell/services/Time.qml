pragma Singleton
import QtQuick
import Quickshell

// The current time, ticking on the minute boundary
Singleton {
    readonly property date now: clock.date
    readonly property string hourMinute: Qt.formatTime(now, "h:mm AP").split(" ")[0]
    readonly property string amPm: Qt.formatTime(now, "AP")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
