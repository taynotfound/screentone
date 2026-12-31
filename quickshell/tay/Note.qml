import QtQuick
import Quickshell
import Quickshell.Widgets

// One notification.
Rectangle {
    id: root
    property var note
    property int more: 0        // older ones from the same app, not shown
    signal moreClicked()
    readonly property bool hovered: hover.hovered
    readonly property bool replying: !!note && Notes.replying === note
    readonly property var acts: (note?.actions ?? []).filter(a => a.identifier !== "default" && a.identifier !== "inline-reply" && a.text)
    color: Cfg.bg; radius: Cfg.s.radius; border.width: 1; border.color: Cfg.line
    implicitHeight: Math.max(60, body.y + body.height + (feet.visible ? 44 : 14) + (replying ? 42 : 0))
    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: m => { const d = root.note.actions.find(a => a.identifier === "default"); if (m.button === Qt.LeftButton && d) d.invoke(); else root.note.dismiss(); }
    }
    AppIcon { x: 14; y: 14; appId: root.note?.desktopEntry || root.note?.appName || ""; fallback: root.note?.appIcon ?? ""; last: "bell"; size: 28; visible: !root.note?.image }
    ClippingRectangle { x: 12; y: 12; width: 34; height: 34; radius: 8; color: "transparent"; visible: !!root.note?.image; Image { anchors.fill: parent; source: root.note?.image ?? ""; fillMode: Image.PreserveAspectCrop } }
    Label { id: title; x: 56; y: 11; width: parent.width - 70; text: root.note?.summary ?? ""; font.weight: Font.Medium }
    Label { id: body; x: 56; y: 33; width: parent.width - 70; text: root.note?.body ?? ""; color: Cfg.dim; font.pixelSize: 14; wrapMode: Text.Wrap; maximumLineCount: 4; textFormat: Text.StyledText }
    Row {
        id: feet
        x: 52; y: body.y + body.height + 8; spacing: 4
        visible: root.acts.length > 0 || root.more > 0 || (root.note?.hasInlineReply ?? false)
        component Word: Tap { id: w; property string text; tip: text; width: wl.implicitWidth + 20; height: 28; Label { id: wl; anchors.centerIn: parent; text: w.text; color: Cfg.accent; font.pixelSize: 14 } }
        Word { visible: root.note?.hasInlineReply ?? false; text: "Reply"; onClicked: Notes.replying = root.replying ? null : root.note }
        Repeater { model: root.acts; Word { required property var modelData; text: modelData.text; onClicked: modelData.invoke() } }
        Word { visible: root.more > 0; text: root.more + " more"; onClicked: root.moreClicked() }
    }
    Field {
        visible: root.replying; x: 56; width: parent.width - 70; anchors.bottom: parent.bottom; anchors.bottomMargin: 10
        hint: root.note?.inlineReplyPlaceholder || "Reply"
        // The list is rebuilt when something new arrives, so the words so far live in Notes.
        function begin() { if (visible) { text = Notes.draft; input.forceActiveFocus(); } }
        onVisibleChanged: begin()
        Component.onCompleted: begin()
        onEdited: Notes.draft = text
        onSent: Notes.reply(root.note, text)
        Keys.onEscapePressed: Notes.replying = null
    }
}
