pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var mic: Pipewire.defaultAudioSource
    readonly property real level: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool micMuted: mic?.audio?.muted ?? false
    function set(v) { if (sink?.audio) sink.audio.volume = Math.max(0, Math.min(1, v)); }
    function step(d) { set(level + d); }
    function toggleMute() { if (sink?.audio) sink.audio.muted = !muted; }
    function toggleMic() { if (mic?.audio) mic.audio.muted = !micMuted; }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }
}
