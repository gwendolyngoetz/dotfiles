import QtQuick
import qs

// A keyboard shortcut in a small outlined box
Rectangle {
    id: root

    property alias text: label.text
    property alias textColor: label.color

    implicitWidth: label.implicitWidth + 14
    implicitHeight: 20
    color: "transparent"
    radius: 6
    border.width: 1
    border.color: Theme.panelBorder

    BodyText {
        id: label
        anchors.centerIn: parent
        color: Theme.muted
        font.pixelSize: 11
        font.weight: Font.Medium
    }
}
