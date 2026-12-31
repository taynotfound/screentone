import QtQuick

// A line to type in.
Rectangle {
    id: root
    property alias text: t.text
    property alias input: t
    property string hint: ""
    signal sent()
    signal edited()
    implicitWidth: 200; implicitHeight: 34; radius: Math.min(Cfg.s.radius, 17); color: Cfg.bg; border.width: 1; border.color: t.activeFocus ? Cfg.accent : Cfg.line
    TextInput {
        id: t
        anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
        verticalAlignment: Text.AlignVCenter; clip: true; color: Cfg.text; selectionColor: Cfg.accent; font.family: "Maerz"; font.pixelSize: 14
        Accessible.name: root.hint
        onAccepted: root.sent()
        onTextEdited: root.edited()
        Label { anchors.verticalCenter: parent.verticalCenter; visible: !t.text; text: root.hint; color: Cfg.dim; font.pixelSize: 14 }
    }
}
