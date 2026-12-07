pragma Singleton
import QtQuick
import Quickshell

// Outputs, workspaces and the old-bar switch; below them, the old bar's geometry, fonts and spacing.
Singleton {
    id: root

    // sway output names, from `swaymsg -t get_outputs`
    readonly property string leftOutput: "DP-1"    // primary: rail, popovers, notifications
    readonly property string rightOutput: "DP-2"   // secondary: sidecar

    // true brings back the old top bar on every monitor instead of the rail and the sidecar
    readonly property bool oldBar: false

    // which workspaces sway puts on which output (`workspace N output <name>` in its config)
    readonly property var leftWorkspaces: [1, 2, 3, 4, 5]
    readonly property var rightWorkspaces: [6, 7, 8, 9, 10]
    readonly property int spotifyWorkspace: 10   // on the rail only while Spotify is open

    // old bar
    readonly property int barHeight: 30
    readonly property int lineSize: 2
    // extra strut reserved beyond the bar
    readonly property int wmMargin: 0
    // slide-down panels (bottom corners) and the album art
    readonly property int panelRadius: 4

    property string fontFamily: "Noto Sans"
    property int fontPixelSize: 15
    property string iconFontFamily: "Font Awesome 5 Free"
    property int iconPixelSize: 17
    property string brandsFontFamily: "Font Awesome 5 Brands"
    property int brandsPixelSize: 17

    // module spacing in px: modules touch, so neighbours sit 2 * modulePadding apart and the
    // last one modulePadding from the screen edge
    readonly property int modulePadding: 10
    readonly property int iconGap: 5   // between a module's icon and its text, which adds about 1px of its own

    // a space of the bar font, the unit of workspacePadding and of the gaps inside panels
    readonly property real spaceWidth: spaceMetrics.advanceWidth + .2
    readonly property int workspacePadding: 3
    readonly property int trayIconSize: 16

    TextMetrics {
        id: spaceMetrics
        font.family: root.fontFamily
        font.pixelSize: root.fontPixelSize
        text: " "
    }
}
