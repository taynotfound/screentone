pragma Singleton
import QtQuick
// The few values DotText needs. The desktop has the full version.
QtObject {
    readonly property color text: "#f2f2f2"
    readonly property color accent: "#a978ff"
    readonly property var s: ({ motion: true })
}
