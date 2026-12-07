pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs
import qs.services
import qs.widgets

// The system tray as one strip. Left click activates an item, middle click is its secondary action,
// right click opens its menu (left click too for menu-only items), scrolling goes to the item.
RailPanel {
    id: root

    readonly property int itemSize: 40

    implicitWidth: row.x + row.width + 4
    implicitHeight: Theme.buttonSize   // as tall as its rail button

    Row {
        id: row
        x: 12
        anchors.verticalCenter: parent.verticalCenter

        SmallLabel {
            height: root.itemSize
            rightPadding: 8
            text: "Tray"
        }

        BodyText {
            visible: SystemTray.items.values.length === 0
            height: root.itemSize
            rightPadding: 8
            color: Theme.muted
            text: "Nothing running"
        }

        Repeater {
            model: SystemTray.items

            delegate: Rectangle {
                id: item

                required property SystemTrayItem modelData

                width: root.itemSize
                height: root.itemSize
                radius: Theme.insetRadius
                color: area.containsMouse ? Theme.selected : "transparent"

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 18
                    source: item.modelData.icon
                }

                // the menu hangs off this window, so the strip stays until the menu is done
                QsMenuAnchor {
                    id: menu
                    menu: item.modelData.menu
                    anchor.item: item
                    anchor.edges: Edges.Top | Edges.Left
                    anchor.gravity: Edges.Top | Edges.Right
                    onClosed: Popovers.close()
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: mouse => {
                        const tray = item.modelData;

                        if (mouse.button === Qt.RightButton || (mouse.button === Qt.LeftButton && tray.onlyMenu)) {
                            if (tray.hasMenu) menu.open();
                            return;
                        }

                        if (mouse.button === Qt.MiddleButton) tray.secondaryActivate();
                        else tray.activate();

                        Popovers.close();
                    }

                    onWheel: wheel => item.modelData.scroll(wheel.angleDelta.y, false)
                }
            }
        }
    }
}
