pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Volume and mute of the default Pipewire sink
Singleton {
    id: root

    readonly property PwNodeAudio audio: Pipewire.defaultAudioSink?.audio ?? null   // null without a sink
    readonly property bool available: audio !== null
    readonly property bool muted: audio?.muted ?? false
    readonly property real volume: audio?.volume ?? 0   // 1 is 100%; a sink can go past that

    function toggleMute() {
        if (root.audio) root.audio.muted = !root.audio.muted;
    }

    // also unmutes
    function setVolume(volume) {
        if (!root.audio) return;

        root.audio.muted = false;
        root.audio.volume = volume;
    }

    function changeVolume(step) {
        root.setVolume(Math.max(0, Math.min(1, root.volume + step)));
    }

    // bind the sink so its volume and mute properties are populated
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
}
