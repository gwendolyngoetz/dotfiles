import QtQuick
import qs
import qs.services
import qs.widgets

// Volume of the default sink: a mute button and a slider
Popover {
    id: root

    title: "Volume"
    detail: !Audio.available ? "–"
        : Audio.muted ? "Muted"
        : Math.round(Audio.volume * 100) + "%"
    implicitWidth: 330

    Item {
        width: parent.width
        height: Theme.buttonSize
        enabled: Audio.available

        IconButton {
            id: mute
            icon: Audio.muted ? "volume-off" : "volume"
            iconColor: Audio.muted ? Theme.dangerText : Theme.text
            background: Audio.muted ? Theme.danger : Theme.inset
            hoverBackground: Audio.muted ? Theme.danger : Theme.selected
            onClicked: Audio.toggleMute()
        }

        VolumeSlider {
            anchors.left: mute.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 2
            height: parent.height
            opacity: Audio.muted ? 0.4 : 1
            value: Audio.volume
            onMoved: value => Audio.setVolume(value)
        }
    }
}
