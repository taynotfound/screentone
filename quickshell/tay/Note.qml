import QtQuick
import Quickshell
import Quickshell.Widgets

// One notification.
Rectangle {
    id: root
    property var note
    readonly property var acts: (note?.actions ?? []).filter(a => a.identifier !== "default" && a.text)
    color: Cfg.bg; radius: Cfg.s.radius; border.width: 1; border.color: Cfg.line
    implicitHeight: Math.max(60, body.y + body.height + (acts.length ? 44 : 14))
    MouseArea {
        anchors.fill: parent; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: m => { const d = root.note.actions.find(a => a.identifier === "default"); if (m.button === Qt.LeftButton && d) d.invoke(); else root.note.dismiss(); }
    }
    AppIcon { x: 14; y: 14; appId: root.note?.desktopEntry || root.note?.appName || ""; fallback: root.note?.appIcon ?? ""; last: "bell"; size: 28; visible: !root.note?.image }
    ClippingRectangle { x: 12; y: 12; width: 34; height: 34; radius: 8; color: "transparent"; visible: !!root.note?.image; Image { anchors.fill: parent; source: root.note?.image ?? ""; fillMode: Image.PreserveAspectCrop } }
    Label { id: title; x: 56; y: 11; width: parent.width - 70; text: root.note?.summary ?? ""; font.weight: Font.Medium }
    Label { id: body; x: 56; y: 33; width: parent.width - 70; text: root.note?.body ?? ""; color: Cfg.dim; font.pixelSize: 14; wrapMode: Text.Wrap; maximumLineCount: 4; textFormat: Text.StyledText }
    Row {
        x: 52; anchors.bottom: parent.bottom; anchors.bottomMargin: 8; spacing: 4
        Repeater { model: root.acts; Tap { id: act; required property var modelData; tip: modelData.text; width: al.implicitWidth + 20; height: 28; onClicked: modelData.invoke(); Label { id: al; anchors.centerIn: parent; text: act.modelData.text; color: Cfg.accent; font.pixelSize: 14 } } }
    }
}
