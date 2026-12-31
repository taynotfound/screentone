import QtQuick
import Quickshell

// What the lock screen shows: the login screen's hills and clock, and one line for the password.
Rectangle {
    id: root
    color: Cfg.bg
    property string hint: ""
    property bool busy: false
    property alias text: input.text
    signal sent(string password)
    signal typed()
    function wrong() { shake.restart(); }
    function focusIt() { input.forceActiveFocus(); }
    Image { anchors.fill: parent; visible: Cfg.s.wall === "image"; source: visible && Cfg.s.wallImage ? "file://" + Cfg.s.wallImage : ""; fillMode: Image.PreserveAspectCrop }
    Hills {
        anchors.fill: parent; visible: Cfg.s.wall !== "image" && Cfg.s.wall !== "plain"
        alive: Cfg.s.motion && Cfg.s.wallMotion !== "off"; hills: Cfg.s.wall === "hills" ? 1 : 0; dots: Cfg.s.wallDots / 100
        hole: Qt.vector4d(box.x - 30, box.y - 30, box.x + box.width + 30, box.y + box.height + 26)
    }
    Rectangle { visible: Cfg.s.wall === "image"; anchors.centerIn: box; width: box.width + 60; height: box.height + 56; radius: Cfg.s.radius + 10; color: Cfg.bg }
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Column {
        id: box
        anchors.centerIn: parent; spacing: 14
        DotText { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(clock.date, "HH:mm"); pitch: 11; mark: Cfg.accent }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.locale("en_GB").toString(clock.date, "dddd d MMMM"); color: Cfg.text; font.family: "Maerz"; font.weight: Font.Medium; font.pixelSize: 20; bottomPadding: 18 }
        Rectangle {
            id: line
            property real push: 0
            width: 300; height: 46; radius: Math.min(23, Cfg.s.radius); color: Cfg.raised; border.width: input.activeFocus ? 2 : 1; border.color: input.activeFocus ? Cfg.accent : Cfg.line
            anchors.horizontalCenter: parent.horizontalCenter; anchors.horizontalCenterOffset: push
            SequentialAnimation on push { id: shake; running: false; loops: 2; NumberAnimation { to: 9; duration: 45 } NumberAnimation { to: -9; duration: 90 } NumberAnimation { to: 0; duration: 45 } }
            Text { x: 14; anchors.verticalCenter: parent.verticalCenter; visible: !input.text; text: "Password"; color: Cfg.dim; font.family: "Maerz"; font.pixelSize: 16 }
            TextInput {
                id: input
                anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                verticalAlignment: TextInput.AlignVCenter; clip: true; focus: true; readOnly: root.busy
                echoMode: TextInput.Password; passwordCharacter: "●"; color: Cfg.text; selectionColor: Cfg.accent; font.family: "Maerz"; font.pixelSize: 16
                Accessible.name: "Password"
                onAccepted: if (text && !root.busy) root.sent(text)
                onTextEdited: root.typed()
                Keys.onEscapePressed: text = ""
            }
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; height: 20; text: root.busy ? "Checking" : root.hint; color: Cfg.dim; font.family: "Maerz"; font.pixelSize: 15 }
    }
}
