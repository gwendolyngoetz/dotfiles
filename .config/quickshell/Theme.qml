pragma Singleton
import QtQuick
import Quickshell

// Design tokens of the rail, its popovers, the sidecar, the launcher and the notifications.
Singleton {
    // text
    readonly property color text: "#ECEBF5"
    readonly property color muted: "#A9A7BF"
    readonly property color label: "#8F8DA6"
    readonly property color placeholder: "#757575"

    // accent: fills, outlines and the active state; accentText for small text and icons
    readonly property color accent: "#5A4799"
    readonly property color accentText: "#8F7FD0"
    readonly property color accentLight: "#B8ACEF"    // on the two dark purples below
    readonly property color accentDim: "#221E36"      // rail button of the open popover
    readonly property color notice: "#1A1730"
    readonly property color noticeBorder: "#3A3360"

    // surfaces
    readonly property color rail: "#121219"
    readonly property color railBorder: "#22222F"
    readonly property color divider: "#24242F"
    readonly property color panel: Qt.rgba(20 / 255, 20 / 255, 28 / 255, 0.86)
    readonly property color panelBorder: "#2A2A3A"
    readonly property color inset: "#1B1B25"
    readonly property color track: "#2A2A38"      // unfilled part of the stat bars
    readonly property color well: "#0B0B11"       // search field and tab strip
    readonly property color selected: "#23232F"   // selected row or tab, and hovered buttons

    // workspace tiles
    readonly property color tile: "#17171F"
    readonly property color tileBorder: "#2C2C3C"
    readonly property color tilePane: "#3A3A4E"
    readonly property color tileFocused: "#1D1A2E"
    readonly property color tileFocusedPane: "#3F3470"
    readonly property color urgent: "#EA51B2"
    readonly property color tileUrgent: "#33162A"
    readonly property color tileUrgentPane: "#8A3A6E"

    // launcher: backgrounds of the app letters
    readonly property list<color> appTiles: ["#4A3A82", "#5A4799", "#7A3F5C", "#3A5C7A", "#8A4A3A"]

    // notifications: the bright border sets them apart from dark windows, where a shadow is invisible
    readonly property color toast: "#161520"
    readonly property color toastBorder: "#6F5DB8"
    readonly property color toastRaised: "#3A3360"   // badge and hovered buttons

    // critical notifications
    readonly property color alert: "#FF6B81"
    readonly property color alertSurface: "#271720"

    // semantic
    readonly property color danger: "#3A1820"
    readonly property color dangerText: "#FFB3C0"
    readonly property color high: "#F2A66A"
    readonly property color low: "#7FB0FF"
    readonly property color good: "#6FD39B"

    // geometry
    readonly property int railWidth: 72
    readonly property int sidecarWidth: 720
    readonly property real landscapeScale: sidecarWidth / 480   // the landscape is drawn 480 wide, then enlarged
    readonly property int windowGap: 8   // kept free beside the rail and the sidecar; sway's `gaps inner`
    readonly property int buttonSize: 44
    readonly property int railButtonMargin: 12    // below the last rail button
    readonly property int railButtonSpacing: 8
    readonly property int panelRadius: 14
    readonly property int insetRadius: 10
    readonly property int panelPadding: 16

    // fonts
    readonly property string bodyFont: "Inter"
    readonly property string numberFont: "Space Grotesk"
    readonly property string monoFont: "JetBrainsMono Nerd Font"
}
