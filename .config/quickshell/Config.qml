pragma Singleton
import QtQuick
import Quickshell

// Outputs and their workspaces
Singleton {
    // sway output names, from `swaymsg -t get_outputs`
    readonly property string leftOutput: "DP-1"    // primary: rail, popovers, notifications
    readonly property string rightOutput: "DP-2"   // secondary: rail without popovers, sidecar

    // which workspaces sway puts on which output (`workspace N output <name>` in its config)
    readonly property var leftWorkspaces: [1, 2, 3, 4, 5]
    readonly property var rightWorkspaces: [6, 7, 8, 9, 10]
    readonly property int spotifyWorkspace: 10   // on the rail only while Spotify is open
}
