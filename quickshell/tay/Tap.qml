import QtQuick
import Quickshell

// Clickable square used all over the shell.
Rectangle {
    id: root
    default property alias content: holder.data
    property bool active: false
    property string tip: ""
    readonly property bool hovered: area.containsMouse
    signal clicked(var mouse)
    onHoveredChanged: QsWindow.window?.hint?.(root, hovered)   // the rail shows names next to its icons
    property bool wheels: false   // off: the page behind scrolls
    signal wheel(var event)
    implicitWidth: 40; implicitHeight: 40
    radius: Math.min(Cfg.s.radius, height / 2)
    color: area.pressed ? Cfg.line : hovered || active ? Cfg.raised : "transparent"
    Behavior on color { ColorAnimation { duration: Cfg.ms } }
    Accessible.role: Accessible.Button
    Accessible.name: tip
    Item { id: holder; anchors.fill: parent }
    MouseArea {
        id: area
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: m => root.clicked(m)
        onWheel: e => { root.wheel(e); e.accepted = root.wheels; }
    }
}
