import QtQuick
import QtQuick.Layouts

// A saved number: slider plus its value.
RowLayout {
    id: num
    property string key
    property real from
    property real to
    property real step: 1
    property string unit: ""
    property real value: key ? Cfg.s[key] : 0
    property string label: key
    signal moved(real v)
    spacing: 10
    Slide { Layout.preferredWidth: 220; wheels: false; label: num.label; from: num.from; to: num.to; step: num.step; value: num.value; onMoved: v => num.key ? Cfg.set(num.key, v) : num.moved(v) }
    Label { Layout.preferredWidth: 66; horizontalAlignment: Text.AlignRight; text: (num.step < 1 ? num.value.toFixed(1) : Math.round(num.value)) + num.unit; color: Cfg.dim; font.family: "Maerz Mono"; font.pixelSize: 13 }
}
