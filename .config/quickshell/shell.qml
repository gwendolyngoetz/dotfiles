//@ pragma UseQApplication
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.bar
import qs.launcher
import qs.notifications

// Top bar on every monitor, the app launcher and the notification daemon.
ShellRoot {
    // one bar per connected monitor
    Variants {
        model: Quickshell.screens

        delegate: Bar {
            required property ShellScreen modelData
            screen: modelData
        }
    }

    Launcher {}

    Notifications {}
}
