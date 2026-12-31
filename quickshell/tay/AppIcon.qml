import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: root
    property string appId
    property string fallback: ""
    property int size: 26
    readonly property string own: Apps.icon(appId)
    implicitWidth: size; implicitHeight: size
    Icon { visible: root.own; name: root.own; size: root.size }
    IconImage {
        visible: !root.own; anchors.fill: parent; anchors.margins: 1
        source: root.own ? "" : Quickshell.iconPath(root.fallback || Apps.entry(root.appId)?.icon || root.appId, "application-x-executable")
    }
}
