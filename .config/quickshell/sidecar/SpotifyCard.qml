import qs.services
import qs.widgets

// The Spotify player, only there while a song is playing or paused
Card {
    title: "Spotify"
    visible: Spotify.hasTrack

    SpotifyPlayer {
        width: parent.width
        coverSize: 150
        titleSize: 22
        textSize: 15
    }
}
