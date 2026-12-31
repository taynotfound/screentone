import QtQuick

// A level as a row of dots.
Row {
    id: root
    property real value: 0
    property color fill: Cfg.accent
    readonly property int n: Math.floor((width + 5) / 11)
    height: 7; spacing: (width - n * 6) / Math.max(1, n - 1)
    Repeater { model: root.n; Rectangle { required property int index; width: 6; height: 6; radius: 3; color: index < Math.round(root.value * root.n) ? root.fill : Cfg.line; Behavior on color { ColorAnimation { duration: Cfg.ms } } } }
}
