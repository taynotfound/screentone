import QtQuick
import QtQuick.Layouts

// A card of settings that belong together, with a quiet title above it.
ColumnLayout {
    id: root
    property string title: ""
    property string note: ""
    default property alias content: box.data
    Layout.fillWidth: true; spacing: 8
    Label { visible: !!root.title; text: root.title; font.weight: Font.DemiBold; Layout.leftMargin: 4 }
    Rectangle {
        Layout.fillWidth: true; implicitHeight: box.implicitHeight; radius: Cfg.s.radius + 2; color: Cfg.raised
        ColumnLayout { id: box; width: parent.width; spacing: 0 }
    }
    Label { visible: !!root.note; text: root.note; Layout.fillWidth: true; Layout.leftMargin: 4; wrapMode: Text.Wrap; elide: Text.ElideNone; color: Cfg.dim; font.pixelSize: 13 }
}
