import QtQuick
import Quickshell.Services.SystemTray
import qs
import qs.bar

// Grid icon, hidden while the system tray is empty; left click slides open the tray panel (see TrayPanel)
Module {
    id: root

    active: SystemTray.items.values.length > 0
    square: true
    clickable: true
    panelOpen: panel.open

    Icon {
        iconStyle: "solid"
        color: Colors.foreground
        text: "\uf00a"   // th
    }

    TrayPanel {
        id: panel
        anchorItem: root
        anchorHovered: root.hovered
    }

    onLeftClicked: panel.toggle()
}
