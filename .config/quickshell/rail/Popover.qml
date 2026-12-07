import QtQuick
import qs
import qs.widgets

// The Vault and Controls popovers: a title with its shortcut on top, and the content below it,
// `contentSpacing` apart
RailPanel {
    id: root

    required property string title
    required property string shortcut
    property int contentSpacing: 12

    default property alias body: column.data

    implicitHeight: column.height + 2 * column.y

    Column {
        id: column
        x: Theme.panelPadding
        y: Theme.panelPadding + 1
        width: root.width - 2 * Theme.panelPadding - 1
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
