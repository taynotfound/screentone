import QtQuick
import Quickshell
import Quickshell.Wayland

// Full-screen click catcher that holds one card. Esc or a click outside closes it.
PanelWindow {
    id: root
    property string name
    property alias card: card
    default property alias content: card.data
    readonly property bool shown: Ui.open === name
    visible: shown
    screen: Ui.at ?? Ui.mainScreen
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "tay-" + name
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    MouseArea { anchors.fill: parent; onClicked: Ui.open = "" }
    Rectangle {
        id: card
        color: Cfg.bg; radius: Cfg.s.radius; border.width: 1; border.color: Cfg.line
        focus: true
        Keys.onEscapePressed: Ui.open = ""
        MouseArea { anchors.fill: parent; z: -1 }
    }
}
