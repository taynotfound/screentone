import QtQuick
import QtQuick.Layouts

// All notifications of one app in the quick panel: a line with its name, then the newest, or all of them unfolded.
ColumnLayout {
    id: root
    property var group
    readonly property bool open: Notes.opened.includes(group.key)
    spacing: 6
    RowLayout {
        Layout.fillWidth: true; spacing: 2
        Label { Layout.fillWidth: true; text: Notes.name(root.group.key) + (root.group.notes.length > 1 ? "  " + root.group.notes.length : ""); color: Cfg.dim; font.pixelSize: 13 }
        BarTool { visible: root.group.notes.length > 1; implicitWidth: 28; implicitHeight: 28; icon: "down"; rotation: root.open ? 180 : 0; tip: root.open ? "Fold" : "Unfold"; onClicked: Notes.fold(root.group.key) }
        BarTool { implicitWidth: 28; implicitHeight: 28; icon: Notes.muted(root.group.key) ? "belloff" : "bell"; tip: Notes.muted(root.group.key) ? "Let it notify again" : "Mute this app"; onClicked: Notes.mute(root.group.key, !Notes.muted(root.group.key)) }
        BarTool { implicitWidth: 28; implicitHeight: 28; icon: "close"; tip: "Clear these"; onClicked: Notes.clear(root.group.key) }
    }
    Repeater {
        model: root.open ? root.group.notes : [root.group.notes[0]]
        Note { required property var modelData; Layout.fillWidth: true; note: modelData; more: root.open ? 0 : root.group.notes.length - 1; color: Cfg.raised; border.width: 0; onMoreClicked: Notes.fold(root.group.key) }
    }
}
