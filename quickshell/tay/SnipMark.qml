import QtQuick
import QtQuick.Shapes

// One thing drawn on a screenshot. Points are in screen coordinates.
Item {
    id: root
    property var m
    property Item photo             // the frozen screen, for hiding things
    readonly property var a: m.pts[0]
    readonly property var b: m.pts[m.pts.length - 1]
    readonly property rect box: Qt.rect(Math.min(a.x, b.x), Math.min(a.y, b.y), Math.abs(a.x - b.x), Math.abs(a.y - b.y))
    readonly property bool line: ["pen", "marker", "arrow"].includes(m.kind)
    readonly property real turn: Math.atan2(b.y - a.y, b.x - a.x)
    function wing(d) { return Qt.point(b.x - 20 * Math.cos(turn + d), b.y - 20 * Math.sin(turn + d)); }
    anchors.fill: parent
    Loader {
        active: root.line; anchors.fill: parent
        sourceComponent: Shape {
            preferredRendererType: Shape.CurveRenderer
            opacity: root.m.kind === "marker" ? 0.4 : 1
            ShapePath {
                strokeColor: root.m.ink; strokeWidth: root.m.kind === "marker" ? 20 : 4; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
                PathPolyline { path: root.m.kind === "arrow" ? [root.a, root.b] : root.m.pts }
            }
            ShapePath {
                strokeColor: root.m.kind === "arrow" ? root.m.ink : "transparent"; strokeWidth: 4; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
                PathPolyline { path: root.m.kind === "arrow" ? [root.wing(0.5), root.b, root.wing(-0.5)] : [] }
            }
        }
    }
    Rectangle { visible: root.m.kind === "box"; x: root.box.x; y: root.box.y; width: root.box.width; height: root.box.height; color: "transparent"; radius: 6; border.width: 4; border.color: root.m.ink }
    // Big blocks of a tiny copy: the letters are gone from the picture, not only covered.
    ShaderEffectSource {
        visible: root.m.kind === "hide" && width > 0 && height > 0
        x: root.box.x; y: root.box.y; width: root.box.width; height: root.box.height
        sourceItem: visible ? root.photo : null; sourceRect: root.box; smooth: false
        textureSize: Qt.size(Math.max(1, Math.ceil(width / 18)), Math.max(1, Math.ceil(height / 18)))
    }
    Rectangle {
        visible: root.m.kind === "number"; x: root.a.x - 16; y: root.a.y - 16; width: 32; height: 32; radius: 16; color: root.m.ink
        Text { anchors.centerIn: parent; text: root.m.text ?? ""; color: root.m.ink.hslLightness > 0.55 ? Cfg.bg : "white"; font.family: "Maerz"; font.pixelSize: 18; font.weight: Font.DemiBold }
    }
    Text { visible: root.m.kind === "text"; x: root.a.x; y: root.a.y - 16; text: root.m.text ?? ""; color: root.m.ink; font.family: "Maerz"; font.pixelSize: 26; font.weight: Font.DemiBold; style: Text.Outline; styleColor: root.m.ink.hslLightness > 0.4 ? "#161618" : "white" }
}
