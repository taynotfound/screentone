import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

ColumnLayout {
    id: root
    readonly property var ad: Bluetooth.defaultAdapter
    readonly property var devs: [...Bluetooth.devices.values].filter(d => d.paired || d.connected || (d.deviceName && d.deviceName.replace(/-/g, ":") !== d.address)).sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))
    spacing: 24
    Component.onDestruction: if (ad?.discovering) ad.discovering = false
    Group {
        Line { text: "Bluetooth"; sub: root.ad ? "" : "No adapter found"; Switch { enabled: !!root.ad; tip: "Bluetooth"; on: root.ad?.enabled ?? false; onToggled: v => { root.ad.enabled = v; } } }
        Line { visible: !!root.ad?.enabled; text: "Find devices"; sub: root.ad?.discovering ? "Put the device in pairing mode" : ""; Btn { text: root.ad?.discovering ? "Stop" : "Search"; onClicked: root.ad.discovering = !root.ad.discovering } }
    }
    Group {
        visible: !!root.ad?.enabled && root.devs.length > 0; title: "Devices"
        Repeater {
            model: root.ad?.enabled ? root.devs : []
            Line {
                id: row
                required property var modelData
                text: modelData.name
                sub: (modelData.pairing ? "Pairing" : modelData.connected ? "Connected" : modelData.paired ? "Paired" : "New") + (modelData.batteryAvailable ? ", battery " + Math.round(modelData.battery * 100) + " %" : "")
                Btn { visible: row.modelData.paired; text: "Forget"; color: hovered ? Cfg.line : "transparent"; onClicked: row.modelData.forget() }
                Btn { text: !row.modelData.paired ? "Pair" : row.modelData.connected ? "Disconnect" : "Connect"
                    onClicked: { const d = row.modelData; if (!d.paired) { d.trusted = true; d.pair(); } else if (d.connected) d.disconnect(); else d.connect(); } }
            }
        }
    }
}
