import QtQuick
import QtQuick.Layouts

// One-of-several choice.
Flow {
    id: root
    width: 500; Layout.fillWidth: true
    property string key
    property var options: []   // [value, label]
    property var value: key ? Cfg.s[key] : undefined
    signal picked(var v)
    spacing: 4
    Repeater {
        model: root.options
        Tap {
            id: o
            required property var modelData
            readonly property bool on: root.value === modelData[0]
            implicitWidth: t.implicitWidth + 24; implicitHeight: 34; tip: modelData[1]
            color: on ? Cfg.accent : hovered ? Cfg.line : Cfg.raised
            onClicked: root.key ? Cfg.set(root.key, modelData[0]) : root.picked(modelData[0])
            Label { id: t; anchors.centerIn: parent; text: o.modelData[1]; color: o.on ? Cfg.bg : Cfg.text; font.pixelSize: 14; font.weight: o.on ? Font.DemiBold : Font.Normal }
        }
    }
}
