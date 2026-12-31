import QtQuick

// One of a few, side by side. For many choices use Drop.
Rectangle {
    id: root
    property string key
    property var options: []   // [value, label]
    property var value: key ? Cfg.s[key] : undefined
    signal picked(var v)
    implicitWidth: row.implicitWidth + 6; implicitHeight: 34
    radius: Math.min(Cfg.s.radius, 17); color: Cfg.bg; opacity: enabled ? 1 : 0.4
    Row {
        id: row
        x: 3; y: 3; spacing: 2
        Repeater {
            model: root.options
            Tap {
                id: o
                required property var modelData
                readonly property bool on: root.value === modelData[0]
                implicitWidth: t.implicitWidth + 24; implicitHeight: 28; radius: Math.max(0, root.radius - 3); tip: modelData[1]
                color: on ? "#3a3a41" : hovered ? Cfg.raised : "transparent"
                onClicked: root.key ? Cfg.set(root.key, modelData[0]) : root.picked(modelData[0])
                Label { id: t; anchors.centerIn: parent; text: o.modelData[1]; color: o.on ? Cfg.text : Cfg.dim; font.pixelSize: 14; font.weight: o.on ? Font.DemiBold : Font.Normal }
            }
        }
    }
}
