//@ pragma UseQApplication
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs
import qs.bar
import qs.launcher
import qs.notifications
import qs.rail
import qs.sidecar

// The rail with its popovers on the left monitor, the sidecar on the right one, the app launcher
// and the notification daemon. Config.oldBar swaps rail and sidecar for the old top bar.
ShellRoot {
    id: root

    function screensNamed(name) {
        return Quickshell.screens.filter(s => s.name === name);
    }

    // the rail moves to whatever screen is left while its own is off
    readonly property ShellScreen railScreen: screensNamed(Config.leftOutput)[0] ?? Quickshell.screens[0] ?? null

    Variants {
        model: Config.oldBar || root.railScreen === null ? [] : [root.railScreen]

        delegate: Scope {
            id: left

            required property ShellScreen modelData

            Rail { screen: left.modelData }

            PopoverLayer { railScreen: left.modelData }
        }
    }

    Variants {
        model: Config.oldBar ? [] : root.screensNamed(Config.rightOutput)

        delegate: Sidecar {
            required property ShellScreen modelData
            screen: modelData
        }
    }

    Variants {
        model: Config.oldBar ? Quickshell.screens : []

        delegate: Bar {
            required property ShellScreen modelData
            screen: modelData
        }
    }

    Launcher {}

    Notifications {}
}
