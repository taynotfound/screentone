import QtQuick
import QtQuick.Layouts

// One setting in a Group: its name on the left, its control on the right.
Item {
    id: root
    property string text: ""
    property string sub: ""
    default property alias content: right.data
    Layout.fillWidth: true
    implicitHeight: Math.max(sub ? 60 : 50, right.implicitHeight + 16)
    Rectangle { visible: root.y > 0; x: 16; width: parent.width - 32; height: 1; color: Cfg.line }
    Column {
        x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 2; width: Math.max(0, right.x - 28)
        Label { width: parent.width; text: root.text }
        Label { visible: !!root.sub; width: parent.width; text: root.sub; color: Cfg.dim; font.pixelSize: 13 }
    }
    RowLayout { id: right; anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 8 }
}
