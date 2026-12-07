import QtQuick
import qs
import qs.widgets

// The Vault and Controls popovers: a title on top, and the content below it, `contentSpacing` apart
RailPanel {
    id: root

    required property string title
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
            height: 20

            BodyText {
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: 15
                font.weight: Font.DemiBold
                text: root.title
            }
        }
    }
}
