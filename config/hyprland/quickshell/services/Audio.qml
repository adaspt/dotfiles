pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool available: sink?.ready ?? false
    readonly property real volume: sink?.audio?.volume ?? 0 // 0 to 1, above 1 if something boosts it
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool micMuted: source?.audio?.muted ?? false

    readonly property string icon: muted ? "volume_off"
                                 : volume === 0 ? "volume_mute"
                                 : volume < 0.5 ? "volume_down"
                                 : "volume_up"

    // Moving the volume unmutes, like GNOME
    function setVolume(value: real): void {
        if (!sink?.audio)
            return;
        sink.audio.muted = false;
        sink.audio.volume = value;
    }

    function toggleMute(): void {
        if (sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }

    // A node's audio properties stay empty unless something tracks it
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }
}
