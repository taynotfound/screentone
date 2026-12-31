import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

PanelWindow {
    visible: Notes.popups.length > 0
    screen: Ui.mainScreen
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "tay-notes"
    exclusiveZone: 0
    anchors { top: true; right: true }
    margins { top: 12; right: 12 }
    implicitWidth: 360; implicitHeight: Math.max(1, col.implicitHeight)
    color: "transparent"
    Column {
        id: col; width: parent.width; spacing: 8
        Repeater {
            model: Notes.popups
            Note {
                id: n
                required property var modelData
                note: modelData; width: col.width
                Timer { running: n.note.urgency !== NotificationUrgency.Critical; interval: n.note.expireTimeout > 0 ? n.note.expireTimeout : 6000; onTriggered: Notes.hide(n.note) }
            }
        }
    }
}
