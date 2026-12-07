pragma Singleton
import QtQuick
import Quickshell

// Which rail popover is open; there is never more than one
Singleton {
    id: root

    property string current: ""   // vault | controls | tray | spotify, or "" for none
    property real spotifyY: 0   // top of the Spotify tile, which moves with the tiles above it

    function toggle(name) {
        root.current = root.current === name ? "" : name;
    }

    function show(name) {
        root.current = name;
    }

    function close() {
        root.current = "";
    }
}
