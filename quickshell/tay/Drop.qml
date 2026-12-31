import QtQuick
import Quickshell

// One of many, in a list that folds out.
Tap {
    id: root
    property string key
    property var options: []   // [value, label]
    property var value: key ? Cfg.s[key] : undefined
    signal picked(var v)
    readonly property string now: options.find(o => o[0] === value)?.[1] ?? ""
    implicitWidth: Math.min(280, Math.max(130, t.implicitWidth + 50)); implicitHeight: 34
    color: hovered || list.visible ? Cfg.line : Cfg.bg; opacity: enabled ? 1 : 0.4; tip: now
    onClicked: list.visible = !list.visible
    Label { id: t; x: 14; width: parent.width - 46; anchors.verticalCenter: parent.verticalCenter; text: root.now || "Choose"; font.pixelSize: 14 }
    Icon { anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } name: "down"; size: 18; stroke: Cfg.dim }
    PopupWindow {
        id: list
        grabFocus: true
        anchor.item: root; anchor.edges: Edges.Bottom | Edges.Right; anchor.gravity: Edges.Bottom | Edges.Left; anchor.margins.top: 4
        implicitWidth: Math.max(root.width, 200); implicitHeight: Math.min(320, col.implicitHeight + 12)
        color: "transparent"
        Rectangle {
            anchors.fill: parent; color: Cfg.bg; radius: Cfg.s.radius; border.width: 1; border.color: Cfg.line
            Flickable {
                anchors.fill: parent; anchors.margins: 6; clip: true; contentHeight: col.implicitHeight; boundsBehavior: Flickable.StopAtBounds
                Column {
                    id: col; width: parent.width
                    Repeater {
                        model: list.visible ? root.options : []
                        Tap {
                            id: o
                            required property var modelData
                            readonly property bool on: root.value === modelData[0]
                            width: col.width; height: 34; tip: modelData[1]
                            onClicked: { root.key ? Cfg.set(root.key, modelData[0]) : root.picked(modelData[0]); list.visible = false; }   // closing removes this row, so it comes last
                            Label { x: 10; width: parent.width - 44; anchors.verticalCenter: parent.verticalCenter; text: o.modelData[1]; font.pixelSize: 14; font.weight: o.on ? Font.DemiBold : Font.Normal }
                            Icon { visible: o.on; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } name: "check"; size: 18 }
                        }
                    }
                }
            }
        }
    }
}
