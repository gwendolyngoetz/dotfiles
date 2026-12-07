import QtQuick
import qs
import qs.widgets

// Chrome of the Vault and Controls popovers: the panel, and a title with its shortcut on top.
// Content goes below the title, `contentSpacing` apart.
Panel {
    id: root

    required property string title
    required property string shortcut
    property int contentSpacing: 12

    default property alias content: column.data

    color: Theme.popover
    implicitHeight: column.height + 2 * (Theme.panelPadding + border.width)

    // clicks on the panel must not reach the layer behind it, which closes the popover
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    Column {
        id: column
        x: Theme.panelPadding + root.border.width
        y: x
        width: root.width - 2 * x
        spacing: root.contentSpacing

        Item {
            width: parent.width
            height: chip.height

            BodyText {
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: 15
                font.weight: Font.DemiBold
                text: root.title
            }

            KeyChip {
                id: chip
                anchors.right: parent.right
                text: root.shortcut
            }
        }
    }
}
