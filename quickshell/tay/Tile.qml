import QtQuick
import QtQuick.Layouts

// One of several choices, as a large button.
Tap {
    id: root
    property string text
    property bool on: false
    Layout.fillWidth: true; implicitHeight: 52; implicitWidth: 100; tip: text
    color: hovered ? Cfg.line : Cfg.raised; border.width: on ? 2 : 0; border.color: Cfg.accent
    Label { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 15 } text: root.text; color: root.on ? Cfg.text : Cfg.dim; font.weight: root.on ? Font.DemiBold : Font.Normal }
}
