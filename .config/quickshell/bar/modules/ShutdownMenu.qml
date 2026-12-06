import QtQuick
import qs
import qs.bar

// Power icon; left click slides open the session panel (see ShutdownPanel)
Module {
    id: root

    clickable: true
    panelOpen: panel.open

    InkIcon {
        iconStyle: "solid"
        color: Colors.foreground
        text: ""   // power-off
    }

    ShutdownPanel {
        id: panel
        anchorItem: root
        anchorHovered: root.hovered
    }

    onLeftClicked: panel.toggle()
}
