import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire

GridLayout {
    id: root
    readonly property var all: Pipewire.nodes.values.filter(n => n.audio)
    readonly property var outs: all.filter(n => n.type === PwNodeType.AudioSink)
    readonly property var ins: all.filter(n => n.type === PwNodeType.AudioSource)
    readonly property var apps: all.filter(n => n.type === PwNodeType.AudioOutStream)
    function label(n) { return (n.description || n.nickname || n.name).replace(/ Analog (Stereo|Surround.*)$/, ""); }
    columns: 2; rowSpacing: 14; columnSpacing: 10
    PwObjectTracker { objects: root.all }

    component Level: RowLayout {
        id: lv
        property var node
        property string icon: "volume"
        property string iconOff: "mute"
        Tap { tip: "Mute"; onClicked: lv.node.audio.muted = !lv.node.audio.muted; Icon { anchors.centerIn: parent; name: lv.node?.audio?.muted ? lv.iconOff : lv.icon } }
        Slide { Layout.preferredWidth: 330; wheels: false; label: "Volume"; value: lv.node?.audio?.volume ?? 0; fill: lv.node?.audio?.muted ? Cfg.dim : Cfg.accent; onMoved: v => { lv.node.audio.volume = v; } }
        Label { text: Math.round((lv.node?.audio?.volume ?? 0) * 100) + " %"; font.family: "Maerz Mono"; font.pixelSize: 14 }
    }
    component Devices: Column {
        id: dv
        property var nodes
        property var current
        signal picked(var n)
        spacing: 4
        Repeater {
            model: dv.nodes
            Tap {
                id: d
                required property var modelData
                readonly property bool on: modelData === dv.current
                width: 480; height: 40; tip: root.label(modelData); color: on ? Cfg.accent : hovered ? Cfg.line : Cfg.raised
                onClicked: dv.picked(modelData)
                Label { x: 14; width: 450; anchors.verticalCenter: parent.verticalCenter; text: root.label(d.modelData); color: d.on ? Cfg.bg : Cfg.text; font.weight: d.on ? Font.DemiBold : Font.Normal }
            }
        }
    }
    Name { text: "Play sound on" }
    Devices { nodes: root.outs; current: Pipewire.defaultAudioSink; onPicked: n => { Pipewire.preferredDefaultAudioSink = n; } }
    Name { text: "Volume" } Level { node: Pipewire.defaultAudioSink }
    Name { text: "" } Btn { text: "Play a test sound"; onClicked: Sfx.test("notify") }
    Name { text: "Microphone" }
    Devices { nodes: root.ins; current: Pipewire.defaultAudioSource; onPicked: n => { Pipewire.preferredDefaultAudioSource = n; } }
    Name { text: "Mic volume" } Level { node: Pipewire.defaultAudioSource; icon: "mic"; iconOff: "micoff" }
    Head { text: "Apps playing now" }
    Hint { visible: !root.apps.length; text: "Nothing is playing." }
    Repeater {
        model: root.apps
        RowLayout {
            id: ap
            required property var modelData
            Layout.columnSpan: 2; spacing: 10
            Name { text: ap.modelData.properties["application.name"] ?? root.label(ap.modelData); topPadding: 0; Layout.alignment: Qt.AlignVCenter }
            Level { node: ap.modelData }
        }
    }
    Head { text: "Screentone's sounds" }
    Name { text: "Sounds" } Pick { key: "sounds"; options: [[true, "On"], [false, "Off"]] }
    Name { text: "Loudness" }
    RowLayout {
        spacing: 10
        Slide { Layout.preferredWidth: 330; wheels: false; label: "Loudness of the sounds"; value: Cfg.s.soundVolume / 100; onMoved: v => { Cfg.set("soundVolume", Math.round(v * 100)); Sfx.play("volume"); } }
        Label { text: Cfg.s.soundVolume + " %"; font.family: "Maerz Mono"; font.pixelSize: 14 }
    }
    Name { text: "Hello and goodbye" } RowLayout { spacing: 4; Pick { key: "soundStart"; options: [[true, "On"], [false, "Off"]]; Layout.fillWidth: false; Layout.preferredWidth: 110 } Btn { text: "Hear it"; onClicked: Sfx.test("startup") } }
    Name { text: "Notifications" } RowLayout { spacing: 4; Pick { key: "soundNotes"; options: [[true, "On"], [false, "Off"]]; Layout.fillWidth: false; Layout.preferredWidth: 110 } Btn { text: "Hear it"; onClicked: Sfx.test("notify") } }
    Name { text: "Keys and tools" } RowLayout { spacing: 4; Pick { key: "soundKeys"; options: [[true, "On"], [false, "Off"]]; Layout.fillWidth: false; Layout.preferredWidth: 110 } Btn { text: "Hear it"; onClicked: Sfx.test("shutter") } }
    Name { text: "Plugging in" } RowLayout { spacing: 4; Pick { key: "soundPlug"; options: [[true, "On"], [false, "Off"]]; Layout.fillWidth: false; Layout.preferredWidth: 110 } Btn { text: "Hear it"; onClicked: Sfx.test("plug") } }
    Head { text: "More" }
    Name { text: "" } Btn { text: "Ports and profiles"; onClicked: Quickshell.execDetached(["pavucontrol"]) }
}
