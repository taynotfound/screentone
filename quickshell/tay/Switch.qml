import QtQuick

// On or off. With a key it reads and saves that setting itself.
Rectangle {
    id: root
    property string key: ""
    property bool flip: false      // shows the opposite of the saved value
    property bool on: key ? Cfg.s[key] !== flip : false
    property string tip: key
    signal toggled(bool v)
    function go() { if (key) Cfg.set(key, on === flip); else toggled(!on); }
    implicitWidth: 44; implicitHeight: 26; radius: 13
    opacity: enabled ? 1 : 0.4
    color: on ? Cfg.accent : Cfg.line
    border.width: activeFocus ? 2 : 0; border.color: Cfg.text
    activeFocusOnTab: true
    Keys.onSpacePressed: go()
    Accessible.role: Accessible.CheckBox; Accessible.name: tip; Accessible.checked: on
    Behavior on color { ColorAnimation { duration: Cfg.ms } }
    Rectangle {
        width: 18; height: 18; radius: 9; y: 4; x: root.on ? 22 : 4; color: root.on ? Cfg.bg : Cfg.dim
        Behavior on x { NumberAnimation { duration: Cfg.ms; easing.type: Easing.OutCubic } }
    }
    MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: root.go() }
}
