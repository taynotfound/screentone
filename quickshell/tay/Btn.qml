import QtQuick

// Button with a word on it.
Tap {
    id: root
    property alias text: t.text
    property bool strong: false
    implicitWidth: t.implicitWidth + 28; implicitHeight: 34; tip: text
    opacity: enabled ? 1 : 0.4
    color: strong ? Cfg.accent : hovered ? Cfg.line : Cfg.raised
    Label { id: t; anchors.centerIn: parent; font.pixelSize: 14; color: root.strong ? Cfg.bg : Cfg.text; font.weight: root.strong ? Font.DemiBold : Font.Normal }
}
