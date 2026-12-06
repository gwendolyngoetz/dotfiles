import QtQuick
import qs

// An Icon only as wide as its visible glyph. Font Awesome glyphs carry different amounts of
// blank space at their sides, which would make equal gaps between bar modules look uneven.
Item {
    id: root

    property alias text: icon.text
    property alias iconStyle: icon.iconStyle
    property alias color: icon.color

    implicitWidth: Math.round(metrics.tightBoundingRect.width)
    implicitHeight: icon.implicitHeight

    TextMetrics {
        id: metrics
        font: icon.font
        text: icon.text
    }

    Icon {
        id: icon
        x: -Math.round(metrics.tightBoundingRect.x)
    }
}
