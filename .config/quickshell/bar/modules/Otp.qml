import QtQuick
import qs
import qs.bar

// Key icon. Left click slides open the password-store panel (see OtpPanel); right click copies
// the default account's OTP straight away.
Module {
    id: root

    property string defaultAccount: "tools/github"

    square: true
    clickable: true
    panelOpen: panel.open

    Icon {
        iconStyle: "solid"
        color: Colors.foreground
        text: ""   // key
    }

    OtpPanel {
        id: panel
        anchorItem: root
        anchorHovered: root.hovered
    }

    onLeftClicked: panel.toggle()
    onRightClicked: panel.copy(defaultAccount)
}
