import QtQuick
import Quickshell
import Quickshell.Io

// A line icon from icons/, with its accent stroke in the chosen colour.
Item {
    id: root
    property string name
    property color stroke: Cfg.text
    property color accent: Cfg.accent
    property int size: 24
    implicitWidth: size; implicitHeight: size
    FileView { id: svg; path: root.name ? Quickshell.shellPath("icons/" + root.name + ".svg") : ""; blockLoading: true }
    Image {
        anchors.fill: parent
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        source: root.name ? "data:image/svg+xml;utf8," + encodeURIComponent(svg.text().replace(/#ff6a1a/g, String(root.accent)).replace(/#f2f2f2/g, String(root.stroke))) : ""
    }
}
