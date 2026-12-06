pragma Singleton
import QtQuick
import Quickshell

// Bar geometry, fonts and spacing.
Singleton {
    id: root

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
