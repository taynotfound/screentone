import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

ColumnLayout {
    id: root
    readonly property var all: Pipewire.nodes.values.filter(n => n.audio)
    readonly property var outs: all.filter(n => n.type === PwNodeType.AudioSink)
    readonly property var ins: all.filter(n => n.type === PwNodeType.AudioSource)
    readonly property var apps: all.filter(n => n.type === PwNodeType.AudioOutStream)
    function label(n) { return (n.description || n.nickname || n.name).replace(/ Analog (Stereo|Surround.*)$/, ""); }
    spacing: 24
    PwObjectTracker { objects: root.all }

    component Level: RowLayout {
        id: lv
        property var node
        property string icon: "volume"
        property string iconOff: "mute"
        spacing: 6
        Tap { implicitWidth: 34; implicitHeight: 34; tip: "Mute"; onClicked: lv.node.audio.muted = !lv.node.audio.muted; Icon { anchors.centerIn: parent; size: 20; name: lv.node?.audio?.muted ? lv.iconOff : lv.icon } }
        Slide { Layout.preferredWidth: 220; wheels: false; label: "Volume"; value: lv.node?.audio?.volume ?? 0; fill: lv.node?.audio?.muted ? Cfg.dim : Cfg.accent; onMoved: v => { lv.node.audio.volume = v; } }
        Label { Layout.preferredWidth: 50; horizontalAlignment: Text.AlignRight; text: Math.round((lv.node?.audio?.volume ?? 0) * 100) + " %"; color: Cfg.dim; font.family: "Maerz Mono"; font.pixelSize: 13 }
    }
    component Own: Line {
        id: own
        property string key
        property string sound
        Btn { text: "Hear it"; onClicked: Sfx.test(own.sound) }
        Switch { key: own.key; tip: own.text }
    }
    Group {
        Line { text: "Play on"; Drop { value: Pipewire.defaultAudioSink; options: root.outs.map(n => [n, root.label(n)]); onPicked: n => { Pipewire.preferredDefaultAudioSink = n; } } }
        Line { text: "Volume"; Level { node: Pipewire.defaultAudioSink } }
    }
    Group {
        Line { text: "Microphone"; Drop { value: Pipewire.defaultAudioSource; options: root.ins.map(n => [n, root.label(n)]); onPicked: n => { Pipewire.preferredDefaultAudioSource = n; } } }
        Line { text: "Volume"; Level { node: Pipewire.defaultAudioSource; icon: "mic"; iconOff: "micoff" } }
    }
    Group {
        visible: root.apps.length > 0; title: "Playing now"
        Repeater { model: root.apps; Line { id: ap; required property var modelData; text: modelData.properties["application.name"] ?? root.label(modelData); Level { node: ap.modelData } } }
    }
    Group {
        title: "Screentone's own sounds"
        Line { text: "Sounds"; Switch { key: "sounds" } }
        Line { visible: Cfg.s.sounds; text: "Loudness"; Num { from: 0; to: 100; step: 5; unit: " %"; label: "Loudness of the sounds"; value: Cfg.s.soundVolume; onMoved: v => { Cfg.set("soundVolume", v); Sfx.play("volume"); } } }
        Line { visible: Cfg.s.sounds; text: "Set"; Pick { value: Cfg.s.soundPack; options: [["wood", "Wood"], ["glass", "Glass"], ["soft", "Soft"], ["pixel", "Pixel"], ["own", "Own"]]; onPicked: v => Sfx.pack(v) } }
        Own { visible: Cfg.s.sounds; text: "Hello and goodbye"; key: "soundStart"; sound: "startup" }
        Own { visible: Cfg.s.sounds; text: "Notifications"; key: "soundNotes"; sound: "notify" }
        Own { visible: Cfg.s.sounds; text: "Keys and tools"; key: "soundKeys"; sound: "shutter" }
        Own { visible: Cfg.s.sounds; text: "Plugging in"; key: "soundPlug"; sound: "plug" }
    }
    Group {
        visible: Cfg.s.sounds && Cfg.s.soundPack === "own"
        title: "Your sounds"
        note: "Any WAV, OGG, FLAC or MP3 file. It is copied, so the original may move. What you leave out comes from the set Wood."
        Repeater {
            model: [["startup", "Hello"], ["goodbye", "Goodbye"], ["notify", "Notification"], ["urgent", "Urgent notification"], ["timer", "Timer"], ["shutter", "Screenshot"], ["volume", "Volume"], ["record", "Recording starts"], ["recorded", "Recording ends"], ["plug", "Plugged in"], ["unplug", "Unplugged"], ["lock", "Lock"], ["game", "Game mode"], ["error", "Error"]]
            Line {
                id: mine
                required property var modelData
                readonly property string path: Sfx.own[modelData[0]] ?? ""
                text: modelData[1]; sub: path.split("/").pop()
                Btn { visible: !!mine.path; text: "Remove"; onClicked: Sfx.setOwn(mine.modelData[0], "") }
                Btn { text: "Hear it"; onClicked: Sfx.test(mine.modelData[0]) }
                Btn { text: "Choose"; onClicked: { choose.sound = mine.modelData[0]; choose.running = true; } }
            }
        }
    }
    Process {
        id: choose
        property string sound
        command: ["bash", "-c", 'f=$(zenity --file-selection --title="Choose a sound" --file-filter="Sounds | *.wav *.ogg *.oga *.flac *.mp3") || exit; d="$HOME/.local/share/screentone-sounds/$1"; mkdir -p "$d"; cp -f "$f" "$d/" && printf %s "$d/${f##*/}"', "bash", sound]
        stdout: StdioCollector { onStreamFinished: if (text) { Sfx.setOwn(choose.sound, text); Sfx.test(choose.sound); } }
    }
    Group { Line { text: "Ports and profiles"; Btn { text: "Open"; onClicked: Quickshell.execDetached(["pavucontrol"]) } } }
}
