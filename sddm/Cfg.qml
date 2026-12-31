pragma Singleton
import QtQuick
// The few values DotText needs. The desktop has the full version. Main.qml fills in the colours.
QtObject {
    property color bg: "#161618"
    property color raised: "#1f1f22"
    property color line: "#2c2c30"
    property color text: "#f2f2f2"
    property color dim: "#9a9aa2"
    property color accent: "#a978ff"
    readonly property var s: ({ motion: true })
    readonly property bool motion: true
}
