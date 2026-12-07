import QtQuick
import qs.widgets

// A titled sidecar card. The content sits below the title and sets the height.
Panel {
    id: root

    required property string title
    property int titleSpacing: 12
    property int bottomPadding: 15

    default property alias content: slot.data

    implicitHeight: slot.y + slot.height + bottomPadding

    SmallLabel {
        id: heading
        x: 17
        y: 15
        height: 14
        text: root.title
    }

    Item {
        id: slot
        x: heading.x
        y: heading.y + heading.height + root.titleSpacing
        width: root.width - 2 * x
        height: childrenRect.height
    }
}
