pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs
import qs.services

// Cover, track, previous / play / next and the progress of Spotify. The cover is dimmed while paused.
Column {
    id: root

    property int coverSize: 132
    property int titleSize: 15
    property int textSize: 13

    readonly property MprisPlayer player: Spotify.player
    readonly property string artUrl: player?.trackArtUrl ?? ""

    // changes exactly when the shown track does
    readonly property string trackKey: [player?.trackTitle, player?.trackArtist, player?.trackAlbum].join("\n")

    spacing: 14

    onTrackKeyChanged: trackIntro.restart()

    // Quickshell only updates the position when the player reports a change
    Timer {
        interval: 1000
        running: Spotify.playing && root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: root.player.positionChanged()
    }

    // a new track's text fades in with a slight rise
    ParallelAnimation {
        id: trackIntro

        NumberAnimation { target: trackText; property: "opacity"; from: 0; to: 1; duration: 200; easing.type: Easing.OutCubic }
        NumberAnimation { target: trackText; property: "y"; from: 6; to: 0; duration: 200; easing.type: Easing.OutCubic }
    }

    Item {
        width: parent.width
        height: root.coverSize

        ClippingRectangle {
            id: cover

            // the hidden one loads the next cover, then they trade places
            property Image front: coverA
            readonly property Image back: front === coverA ? coverB : coverA

            function load() {
                back.source = root.artUrl;
                if (root.artUrl === "" || back.status === Image.Ready) front = back;
            }

            width: root.coverSize
            height: root.coverSize
            radius: Theme.insetRadius
            color: Theme.inset
            opacity: Spotify.playing ? 1 : 0.5

            Behavior on opacity { NumberAnimation { duration: 150 } }

            Component.onCompleted: load()

            Connections {
                target: root

                function onArtUrlChanged() {
                    cover.load();
                }
            }

            component Cover: Image {
                id: image
                anchors.fill: parent
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                opacity: cover.front === image ? 1 : 0
                onStatusChanged: if (status === Image.Ready && cover.back === image) cover.front = image

                Behavior on opacity { NumberAnimation { duration: 200 } }
            }

            StrokeIcon {
                anchors.centerIn: parent
                visible: cover.front.status !== Image.Ready
                name: "spotify"
                size: 40
                strokeWidth: 1.5
                color: Theme.muted
            }

            Cover { id: coverA }
            Cover { id: coverB }
        }

        Item {
            anchors.left: cover.right
            anchors.leftMargin: 16
            anchors.right: parent.right
            height: parent.height

            Column {
                id: trackText
                width: parent.width
                spacing: 3

                BodyText {
                    width: parent.width
                    elide: Text.ElideRight
                    font.pixelSize: root.titleSize
                    font.weight: Font.DemiBold
                    maximumLineCount: 2
                    wrapMode: Text.Wrap
                    text: root.player?.trackTitle ?? ""
                }

                BodyText {
                    width: parent.width
                    elide: Text.ElideRight
                    font.pixelSize: root.textSize
                    text: root.player?.trackArtist ?? ""
                }

                BodyText {
                    width: parent.width
                    elide: Text.ElideRight
                    color: Theme.muted
                    font.pixelSize: root.textSize - 1
                    text: root.player?.trackAlbum ?? ""
                }
            }

            Row {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8

                component ControlButton: IconButton {
                    radius: height / 2
                    background: "transparent"
                    hoverBackground: enabled ? Theme.selected : background
                    opacity: enabled ? 1 : 0.4
                }

                ControlButton {
                    icon: "previous"
                    enabled: root.player?.canGoPrevious ?? false
                    onClicked: root.player.previous()
                }

                ControlButton {
                    icon: Spotify.playing ? "pause" : "play"
                    background: Theme.accent
                    hoverBackground: Qt.lighter(Theme.accent, 1.15)
                    enabled: root.player?.canTogglePlaying ?? false
                    onClicked: root.player.togglePlaying()
                }

                ControlButton {
                    icon: "next"
                    enabled: root.player?.canGoNext ?? false
                    onClicked: root.player.next()
                }
            }
        }
    }

    SeekBar {
        width: parent.width
        visible: length > 0
        position: root.player?.position ?? 0
        length: root.player?.length ?? 0
        seekable: (root.player?.canSeek ?? false) && (root.player?.positionSupported ?? false)
        onSeeked: position => { if (root.player) root.player.position = position; }
    }
}
