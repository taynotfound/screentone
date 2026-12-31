import QtQuick
import Quickshell
import Quickshell.Wayland

// Circles, boxes, arrows and labels Claude draws to show you something. Clicks go through.
PanelWindow {
    id: root
    readonly property var here: Claude.s.marks.filter(m => m.x >= screen.x && m.x < screen.x + screen.width && m.y >= screen.y && m.y < screen.y + screen.height)
    visible: here.length > 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "tay-marks"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: Region {}
    Repeater {
        model: root.here
        Item {
            id: m
            required property var modelData
            readonly property string kind: modelData.kind
            readonly property real w: kind === "target" ? 34 : kind === "arrow" ? 0 : Math.max(28, modelData.w)
            readonly property real h: kind === "target" ? 34 : kind === "arrow" ? 0 : Math.max(28, modelData.h)
            x: modelData.x - root.screen.x; y: modelData.y - root.screen.y
            Rectangle {   // dark edge keeps the ring readable on bright windows
                visible: m.kind !== "arrow"; anchors.centerIn: parent; width: m.w + 12; height: m.h + 12; color: "transparent"
                radius: m.kind === "box" ? Cfg.s.radius + 3 : Math.min(width, height) / 2; border.width: 7; border.color: Qt.alpha(Cfg.bg, 0.75)
                Rectangle { anchors.fill: parent; anchors.margins: 2; color: "transparent"; radius: Math.max(0, parent.radius - 2); border.width: 3; border.color: Cfg.accent }
                scale: 1; NumberAnimation on scale { running: Cfg.s.motion; from: 1.5; to: 1; duration: Game.on ? 0 : 260; easing.type: Easing.OutCubic }
            }
            Canvas {
                id: arrow
                readonly property int sx: m.x > 110 ? -1 : 1
                readonly property int sy: m.y > 110 ? -1 : 1
                visible: m.kind === "arrow"; width: 100; height: 100; x: sx < 0 ? -100 : 0; y: sy < 0 ? -100 : 0
                onPaint: { const c = getContext("2d"), X = sx < 0 ? 96 : 4, Y = sy < 0 ? 96 : 4; c.reset(); c.lineCap = c.lineJoin = "round";
                    for (const [w, col] of [[10, Qt.alpha(Cfg.bg, 0.75)], [5, Cfg.accent]]) { c.lineWidth = w; c.strokeStyle = col; c.beginPath(); c.moveTo(X + sx * 78, Y + sy * 78); c.lineTo(X, Y); c.moveTo(X + sx * 30, Y); c.lineTo(X, Y); c.lineTo(X, Y + sy * 30); c.stroke(); } }
            }
            Rectangle {
                visible: !!m.modelData.label; color: Cfg.bg; border.width: 1; border.color: Cfg.accent; radius: Math.min(Cfg.s.radius, height / 2)
                width: Math.min(t.implicitWidth + 24, 360); height: 32
                readonly property real wantX: m.kind === "arrow" ? arrow.sx * 78 - width / 2 : -width / 2
                readonly property real wantY: m.kind === "arrow" ? (arrow.sy < 0 ? -78 - height : 78) : (m.y + m.h / 2 + 50 > root.height ? -m.h / 2 - 12 - height : m.h / 2 + 12)
                x: Math.max(8 - m.x, Math.min(root.width - width - 8 - m.x, wantX)); y: wantY
                Label { id: t; anchors.centerIn: parent; width: Math.min(implicitWidth, 336); text: m.modelData.label ?? ""; font.weight: Font.Medium }
            }
        }
    }
}
