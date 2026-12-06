pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs

// Panel that slides down from a bar module and lists the system tray items, icon and name.
// Left click activates an item, middle click is its secondary action, right click opens its
// menu (left click too for menu-only items), scrolling goes to the item. Clicks close the panel.
// The window chrome — frame, slide animation, hover-close — lives in SlidePanel.
SlidePanel {
    id: root

    property int rowHeight: Config.barHeight
    property int rowPadding: 10
    property int panelWidth: 200   // fixed; longer names are elided

    // sized from the item count, not from a layout, which only measures itself once its
    // window renders
    Item {
        implicitWidth: root.panelWidth
        implicitHeight: SystemTray.items.values.length * root.rowHeight

        Column {
            Repeater {
                model: SystemTray.items

                delegate: Rectangle {
                    id: row
                    required property SystemTrayItem modelData

                    width: root.panelWidth
                    height: root.rowHeight
                    color: rowArea.containsMouse ? Colors.hover : "transparent"

                    IconImage {
                        id: icon
                        anchors.verticalCenter: parent.verticalCenter
                        x: root.rowPadding
                        implicitSize: Config.trayIconSize
                        source: row.modelData.icon
                    }

                    Label {
                        anchors.left: icon.right
                        anchors.leftMargin: root.rowPadding
                        anchors.right: parent.right
                        anchors.rightMargin: root.rowPadding
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: row.modelData.title || row.modelData.tooltipTitle || row.modelData.id
                    }

                    // hangs off the bar module, not the row: the menu grabs input, which a
                    // popup may only do from a parent that is not itself an ungrabbed popup
                    QsMenuAnchor {
                        id: menu
                        menu: row.modelData.menu
                        anchor.item: root.anchorItem
                        anchor.edges: Edges.Bottom | Edges.Left
                        anchor.gravity: Edges.Bottom | Edges.Right
                    }

                    MouseArea {
                        id: rowArea
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: mouse => {
                            root.hide();

                            if (mouse.button === Qt.LeftButton && !row.modelData.onlyMenu) row.modelData.activate();
                            else if (mouse.button === Qt.MiddleButton) row.modelData.secondaryActivate();
                            else if (row.modelData.hasMenu) menu.open();
                        }

                        onWheel: wheel => row.modelData.scroll(wheel.angleDelta.y, false)
                    }
                }
            }
        }
    }
}
