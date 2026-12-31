import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

GridLayout {
    id: root
    readonly property var ad: Bluetooth.defaultAdapter
    readonly property var devs: [...Bluetooth.devices.values].filter(d => d.paired || d.connected || (d.deviceName && d.deviceName.replace(/-/g, ":") !== d.address)).sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))
    columns: 2; rowSpacing: 14; columnSpacing: 10
    Component.onDestruction: if (ad?.discovering) ad.discovering = false
    Hint { visible: !root.ad; text: "No Bluetooth adapter found." }
    Name { visible: !!root.ad; text: "Bluetooth" }
    Pick { visible: !!root.ad; value: root.ad?.enabled; options: [[true, "On"], [false, "Off"]]; onPicked: v => { root.ad.enabled = v; } }
    Name { visible: !!root.ad?.enabled; text: "Find devices" }
    Pick { visible: !!root.ad?.enabled; value: root.ad?.discovering; options: [[true, "Search"], [false, "Stop"]]; onPicked: v => { root.ad.discovering = v; } }
    Hint { visible: !!root.ad?.enabled && !root.devs.length; text: root.ad?.discovering ? "Searching. Put the device in pairing mode." : "No devices yet. Press Search." }
    Repeater {
        model: root.ad?.enabled ? root.devs : []
        Rectangle {
            id: row
            required property var modelData
            Layout.columnSpan: 2; Layout.fillWidth: true; implicitHeight: 52; color: Cfg.raised; radius: Cfg.s.radius
            Label { x: 14; y: 8; width: parent.width - 260; text: row.modelData.name; font.weight: Font.Medium }
            Label { x: 14; y: 28; color: Cfg.dim; font.pixelSize: 13; text: (row.modelData.pairing ? "Pairing" : row.modelData.connected ? "Connected" : row.modelData.paired ? "Paired" : "New") + (row.modelData.batteryAvailable ? ", battery " + Math.round(row.modelData.battery * 100) + " %" : "") }
            Row {
                anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter } spacing: 6
                Btn { visible: row.modelData.paired; text: "Forget"; color: hovered ? Cfg.line : "transparent"; onClicked: row.modelData.forget() }
                Btn { strong: !row.modelData.connected; text: !row.modelData.paired ? "Pair" : row.modelData.connected ? "Disconnect" : "Connect"
                    onClicked: { const d = row.modelData; if (!d.paired) { d.trusted = true; d.pair(); } else if (d.connected) d.disconnect(); else d.connect(); } }
            }
        }
    }
}
