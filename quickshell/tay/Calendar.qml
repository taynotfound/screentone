import QtQuick
import QtQuick.Layouts
import Quickshell

// Clock, month and quick timers. Opens from the clock on the bar.
Overlay {
    id: root
    name: "calendar"
    readonly property string rail: Cfg.bar(screen?.name).side
    property int ahead: 0   // months from now
    readonly property var first: new Date(clock.date.getFullYear(), clock.date.getMonth() + ahead, 1)
    readonly property var start: new Date(first.getFullYear(), first.getMonth(), 1 - (first.getDay() + 6) % 7)   // the Monday before
    readonly property var en: Qt.locale("en_GB")
    function day(i) { return new Date(start.getFullYear(), start.getMonth(), start.getDate() + i); }
    function week(d) { const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate() + 3)); return 1 + Math.floor((t - Date.UTC(t.getUTCFullYear(), 0, 1)) / 604800000); }   // of the Monday d, ISO
    onShownChanged: ahead = 0
    SystemClock { id: clock; precision: SystemClock.Minutes }
    card.width: 372; card.height: col.implicitHeight + 36
    card.x: rail === "left" ? 10 : width - card.width - 10
    card.y: rail === "top" ? 10 : height - card.height - 10
    ColumnLayout {
        id: col
        x: 18; y: 18; width: parent.width - 36; spacing: 14
        Row {
            Layout.alignment: Qt.AlignHCenter; Layout.topMargin: 4
            DotText { text: Qt.formatTime(clock.date, "HH:mm"); pitch: 7; mark: Cfg.accent }
        }
        Label { Layout.alignment: Qt.AlignHCenter; text: root.en.toString(clock.date, "dddd d MMMM yyyy"); color: Cfg.dim }
        RowLayout {
            Tap { tip: "Month before"; onClicked: root.ahead--; Icon { anchors.centerIn: parent; name: "arrow"; rotation: -135; size: 20 } }
            Tap { Layout.fillWidth: true; tip: "Back to today"; onClicked: root.ahead = 0; Label { anchors.centerIn: parent; text: root.en.toString(root.first, "MMMM yyyy"); font.weight: Font.DemiBold } }
            Tap { tip: "Month after"; onClicked: root.ahead++; Icon { anchors.centerIn: parent; name: "arrow"; rotation: 45; size: 20 } }
        }
        Grid {
            columns: 8; Layout.alignment: Qt.AlignHCenter
            WheelHandler { onWheel: e => root.ahead += e.angleDelta.y > 0 ? -1 : 1 }
            Repeater { model: ["", "Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]; Label { required property string modelData; width: 42; height: 26; horizontalAlignment: Text.AlignHCenter; text: modelData; color: Cfg.dim; font.pixelSize: 13 } }
            Repeater {
                model: 48
                Item {
                    id: cell
                    required property int index
                    readonly property bool side: index % 8 === 0
                    readonly property var date: root.day(Math.floor(index / 8) * 7 + (side ? 0 : index % 8 - 1))
                    readonly property bool today: !side && date.toDateString() === clock.date.toDateString()
                    width: 42; height: 36
                    Rectangle { visible: cell.today; anchors.centerIn: parent; width: 32; height: 32; radius: 16; color: Cfg.accent }
                    Label { anchors.centerIn: parent; text: cell.side ? root.week(cell.date) : cell.date.getDate(); font.family: cell.side ? "Maerz Mono" : "Maerz"; font.pixelSize: cell.side ? 11 : 15; font.weight: cell.today ? Font.DemiBold : Font.Normal
                        color: cell.today ? Cfg.bg : cell.side || cell.date.getMonth() !== root.first.getMonth() ? Cfg.dim : Cfg.text; opacity: !cell.side && cell.date.getMonth() !== root.first.getMonth() ? 0.5 : 1 }
                }
            }
        }
        RowLayout {
            spacing: 6
            Icon { name: "clock"; size: 22 }
            Repeater { model: [5, 10, 25, 60]; Btn { required property int modelData; Layout.fillWidth: true; text: modelData + " min"; tip: "Timer for " + modelData + " minutes"; onClicked: Timers.add(modelData * 60, modelData + " minutes") } }
        }
        Repeater {
            model: Timers.list
            RowLayout {
                id: tm
                required property var modelData
                Label { Layout.fillWidth: true; text: tm.modelData.label }
                Label { text: Timers.left(tm.modelData); font.family: "Maerz Mono" }
                Btn { text: "Cancel"; tip: "Cancel " + tm.modelData.label; onClicked: Timers.drop(tm.modelData) }
            }
        }
    }
}
