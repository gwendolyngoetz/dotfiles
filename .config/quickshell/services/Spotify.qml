pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// The running Spotify, from Mpris
Singleton {
    id: root

    // null once Spotify is closed
    readonly property MprisPlayer player: Mpris.players.values.find(p =>
        p.dbusName === "org.mpris.MediaPlayer2.spotify" || p.identity === "Spotify") ?? null

    readonly property bool open: player !== null
    readonly property bool playing: player?.playbackState === MprisPlaybackState.Playing
    readonly property bool hasTrack: playing || player?.playbackState === MprisPlaybackState.Paused
}
