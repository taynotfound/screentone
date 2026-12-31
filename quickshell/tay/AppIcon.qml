import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: root
    property string appId
    property string fallback: ""
    property string last: ""   // own icon to use when the app has none at all
    property int size: 26
    readonly property string theirs: fallback || Apps.entry(appId)?.icon || appId
    readonly property string own: Apps.icon(appId) || (last && !/^(\/|file:)/.test(theirs) && !Quickshell.iconPath(theirs, true) ? last : "")
    implicitWidth: size; implicitHeight: size
    Icon { visible: root.own; name: root.own; size: root.size }
    IconImage {
        visible: !root.own; anchors.fill: parent; anchors.margins: 1
        source: root.own ? "" : Quickshell.iconPath(root.theirs, "application-x-executable")
    }
}
