import QtQuick
import qs.widgets

// A titled sidecar card. The content sits below the title and sets the height.
Panel {
    id: root

    required property string title

    default property alias content: slot.data

    implicitHeight: slot.y + slot.height + 19

    SmallLabel {
        x: 19
        y: 17
        height: 14
        text: root.title
    }

    Item {
        id: slot
        x: 19
        y: 45
        width: root.width - 2 * x
        height: childrenRect.height
    }
}
