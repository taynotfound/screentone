import QtQuick
import Quickshell
import Quickshell.Wayland

// What dictation hears, at the bottom of the screen in use. Clicks go through to the window below.
PanelWindow {
    id: root
    readonly property bool on: Dictate.state !== "idle"
    onOnChanged: if (on) screen = Ui.keyScreen
    visible: on
    screen: Ui.mainScreen
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "tay-dictate"
    exclusiveZone: 0
    anchors.bottom: true; margins.bottom: 60
    implicitWidth: 560; implicitHeight: 58
    color: "transparent"
    mask: Region {}
    Rectangle {
        anchors.fill: parent; color: Cfg.bg; radius: Cfg.s.radius; border.width: 1; border.color: Cfg.accent
        Icon { id: mic; x: 14; anchors.verticalCenter: parent.verticalCenter; name: "mic" }
        Row {
            x: 50; anchors.verticalCenter: parent.verticalCenter; spacing: 4
            Repeater { model: 5; Rectangle { required property int index; width: 6; height: 6; radius: 3; color: Dictate.state === "listening" && Dictate.level * 5 > index ? Cfg.accent : Cfg.knob } }
        }
        Label {
            x: 116; width: parent.width - 130; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideLeft; color: Dictate.text ? Cfg.text : Cfg.dim
            text: Dictate.text || (Dictate.state === "writing" ? "Writing" : Dictate.auto ? "Speak. A pause ends it." : "Speak, then let go")
        }
    }
}
