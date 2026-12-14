//@ pragma UseQApplication
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs
import qs.launcher
import qs.notifications
import qs.rail
import qs.sidecar

// The rail with its popovers on the left monitor, a rail without them and the sidecar on the right
// one, the app launcher and the notification daemon
ShellRoot {
    id: root

    function screensNamed(name) {
        return Quickshell.screens.filter(s => s.name === name);
    }

    // the rail moves to whatever screen is left while its own is off
    readonly property ShellScreen railScreen: screensNamed(Config.leftOutput)[0] ?? Quickshell.screens[0] ?? null

    // the right monitor's rail shows its workspaces; without one the rail with the popovers shows both
    readonly property var rightRailScreens: screensNamed(Config.rightOutput).filter(s => s !== railScreen)

    Variants {
        model: root.railScreen === null ? [] : [root.railScreen]

        delegate: Scope {
            id: left

            required property ShellScreen modelData

            Rail {
                screen: left.modelData
                showRight: root.rightRailScreens.length === 0
            }

            PopoverLayer { railScreen: left.modelData }
        }
    }

    // not while the rail with the popovers is on that screen
    Variants {
        model: root.rightRailScreens

        delegate: Rail {
            required property ShellScreen modelData
            screen: modelData
            hasPopovers: false
            showLeft: false
        }
    }

    Variants {
        model: root.screensNamed(Config.rightOutput)

        delegate: Sidecar {
            required property ShellScreen modelData
            screen: modelData
        }
    }

    Launcher {}

    Notifications {}
}
