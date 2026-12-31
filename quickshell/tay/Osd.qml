import QtQuick
import Quickshell
import Quickshell.Wayland

// Volume and brightness display: a row of dots, shown for a moment after a change.
PanelWindow {
    id: root
    property bool ready: false
    property bool on: false
    property bool lamp: false
    function flash(isLamp) { lamp = !!isLamp; if (ready && Ui.open !== "panel") { if (!on) screen = Ui.keyScreen; on = true; off.restart(); } }
    visible: on
    screen: Ui.mainScreen
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "tay-osd"
    exclusiveZone: 0
    anchors.bottom: true
    margins.bottom: 60
    implicitWidth: 300; implicitHeight: 54
    color: "transparent"
    mask: Region {}
    Connections { target: Audio; function onLevelChanged() { root.flash(); if (root.ready) Sfx.play("volume", "soundKeys"); } function onMutedChanged() { root.flash(); } }
    Connections { target: Screens; function onChanged() { root.flash(true); } }
    Timer { running: true; interval: 2500; onTriggered: root.ready = true }
    Timer { id: off; interval: 1300; onTriggered: root.on = false }
    Rectangle {
        anchors.fill: parent; color: Cfg.bg; radius: Cfg.s.radius; border.width: 1; border.color: Cfg.line
        Icon { x: 14; anchors.verticalCenter: parent.verticalCenter; name: root.lamp ? "sun" : Audio.muted ? "mute" : "volume" }
        Slide { x: 52; width: 230; anchors.verticalCenter: parent.verticalCenter; value: root.lamp ? Screens.level : Audio.level; fill: !root.lamp && Audio.muted ? Cfg.dim : Cfg.accent }
    }
}
