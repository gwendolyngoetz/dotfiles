import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import qs
import qs.services
import qs.widgets

// The Spotify player, tinted by the blurred cover; the tint is dimmed while paused. Closes when
// Spotify does.
RailPanel {
    id: root

    readonly property bool spotifyOpen: Spotify.open

    implicitWidth: 420
    implicitHeight: player.height + 2 * Theme.panelPadding

    onSpotifyOpenChanged: if (!spotifyOpen) Popovers.close()

    // the tint, inside the panel's border
    ClippingRectangle {
        anchors.fill: parent
        anchors.topMargin: 1
        anchors.rightMargin: 1
        anchors.bottomMargin: 1
        radius: root.corner - 1
        color: "transparent"

        Image {
            id: tint
            anchors.fill: parent
            visible: false
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: 128   // the blur hides the detail anyway
            source: player.artUrl
        }

        MultiEffect {
            anchors.fill: parent
            source: tint
            blurEnabled: true
            blur: 1
            blurMax: 64
            opacity: tint.status !== Image.Ready ? 0 : Spotify.playing ? 1 : 0.5

            Behavior on opacity { NumberAnimation { duration: 300 } }
        }

        // keeps the text readable, and the left edge in the rail's color
        Rectangle {
            anchors.fill: parent

            gradient: Gradient {
                orientation: Gradient.Horizontal

                GradientStop { position: 0; color: Theme.rail }
                GradientStop { position: 0.5; color: Qt.alpha(Theme.rail, 0.8) }
                GradientStop { position: 1; color: Qt.alpha(Theme.rail, 0.7) }
            }
        }
    }

    SpotifyPlayer {
        id: player
        x: Theme.panelPadding
        y: Theme.panelPadding
        width: parent.width - 2 * Theme.panelPadding
    }
}
