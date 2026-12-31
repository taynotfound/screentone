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
    Slide { Layout.preferredWidth: 330; wheels: false; label: num.key; from: num.from; to: num.to; step: num.step; value: Cfg.s[num.key]; onMoved: v => Cfg.set(num.key, v) }
    Label { text: (num.step < 1 ? Cfg.s[num.key].toFixed(1) : Cfg.s[num.key]) + num.unit; font.family: "Maerz Mono"; font.pixelSize: 14 }
}
