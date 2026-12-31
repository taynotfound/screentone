import QtQuick
import Quickshell
import Quickshell.Wayland

// Name and alignment lines on every real screen while the Screens page asks for them. Follows the draft live.
PanelWindow {
    id: root
    readonly property var me: Monitors.get(screen.name)
    readonly property var line: Monitors.line
    visible: Ui.guides && !!me
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "tay-guides"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: Region {}
    Repeater {
        model: root.line && root.me ? [0.1, 0.5, 0.9] : []
        Rectangle {
            required property real modelData
            readonly property real at: Math.round(root.line.from + (root.line.to - root.line.from) * modelData - (root.line.across ? root.me.y : root.me.x))
            color: Cfg.accent
            x: root.line.across ? 0 : at - 1; y: root.line.across ? at - 1 : 0
            width: root.line.across ? root.width : 3; height: root.line.across ? 3 : root.height
        }
    }
    Rectangle {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 40 }
        width: nm.implicitWidth + 44; height: 60; radius: Cfg.s.radius; color: Cfg.bg; border.width: 2; border.color: Cfg.accent
        Label { id: nm; anchors.centerIn: parent; text: root.me?.label ?? ""; font.pixelSize: 24; font.weight: Font.DemiBold }
    }
}
