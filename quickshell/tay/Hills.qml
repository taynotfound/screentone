import QtQuick

// The dot hills. They follow the time of day, so boot, login, lock and desktop show the same hills at the same moment.
ShaderEffect {
    id: root
    property bool alive: true
    property real speed: 1
    property real time: { const d = new Date(); return d.getHours() * 3600 + d.getMinutes() * 60 + d.getSeconds() + d.getMilliseconds() / 1000; }
    property real dots: 1
    property real hills: 1
    property real rise: 1
    property real hover: 0
    property real ring: 9
    property size size: Qt.size(width, height)
    property point mouse: Qt.point(0, 0)
    property point drop: Qt.point(0, 0)
    property vector4d hole: Qt.vector4d(-9, -9, -9, -9)
    property color accent: Cfg.accent
    property color ground: Cfg.bg
    property color ink: Cfg.text
    fragmentShader: Qt.resolvedUrl("wall.frag.qsb")
    // 30 pictures a second are enough for dots and keep the graphics card asleep.
    Timer { running: root.alive && root.visible; repeat: true; interval: 33; onTriggered: { root.time += 0.033 * root.speed; if (root.ring < 9) root.ring += 0.033; } }
}
