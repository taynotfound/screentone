import QtQuick

// Slider drawn as a row of dots.
Item {
    id: root
    property real from: 0
    property real to: 1
    property real value: 0
    property real step: 0
    property color fill: Cfg.accent
    property string label: ""
    property bool wheels: true
    signal moved(real v)
    implicitHeight: 28; implicitWidth: 200
    activeFocusOnTab: true
    readonly property int n: Math.max(2, Math.floor(width / 11))
    readonly property real frac: Math.max(0, Math.min(1, (value - from) / (to - from)))
    function put(f) { let v = from + Math.max(0, Math.min(1, f)) * (to - from); if (step) v = Math.round(v / step) * step; moved(v); }
    readonly property real nudge: (step || (to - from) / 20) / (to - from)
    Accessible.role: Accessible.Slider; Accessible.name: label
    Keys.onLeftPressed: put(frac - nudge)
    Keys.onRightPressed: put(frac + nudge)
    Repeater {
        model: root.n
        Rectangle {
            required property int index
            readonly property int head: Math.round(root.frac * (root.n - 1))
            readonly property bool lit: index <= head && root.frac > 0
            width: index === head ? 13 : lit ? 7 : 4; height: width; radius: width / 2
            x: index * (root.width - 13) / (root.n - 1) + 6.5 - width / 2; y: (root.height - height) / 2
            color: index === head ? (root.activeFocus ? Cfg.text : root.fill) : lit ? root.fill : "#4a4a51"
        }
    }
    MouseArea {
        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
        onPressed: m => root.put((m.x - 6.5) / (width - 13))
        onPositionChanged: m => root.put((m.x - 6.5) / (width - 13))
        onWheel: e => { if (root.wheels) root.put(root.frac + (e.angleDelta.y > 0 ? 1 : -1) * root.nudge); else e.accepted = false; }
    }
}
