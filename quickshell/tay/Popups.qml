import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

PanelWindow {
    visible: Notes.popups.length > 0
    screen: Ui.mainScreen
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "tay-notes"
    // Takes the keyboard only while something is being answered.
    WlrLayershell.keyboardFocus: Notes.popups.includes(Notes.replying) && Ui.open !== "panel" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusiveZone: 0
    anchors { top: true; right: true }
    margins { top: 12; right: 12 }
    implicitWidth: 360; implicitHeight: Math.max(1, col.implicitHeight)
    color: "transparent"
    Column {
        id: col; width: parent.width; spacing: 8
        Repeater {
            model: Notes.popupGroups
            Note {
                id: n
                required property var modelData
                note: modelData.notes[0]; more: modelData.notes.length - 1; width: col.width
                onMoreClicked: { Notes.opened = [...Notes.opened, modelData.key]; Notes.hideApp(modelData.key); Ui.toggle("panel"); }
                Timer { running: !n.hovered && !n.replying && n.note?.urgency !== NotificationUrgency.Critical; interval: n.note?.expireTimeout > 0 ? n.note.expireTimeout : 6000; onTriggered: Notes.hideApp(n.modelData.key) }
            }
        }
    }
}
