import QtQuick
import "."

// Login screen in the style of the desktop. Enter logs in; the last name and Hyprland are preselected.
Rectangle {
    id: root
    width: 1920; height: 1080
    color: Cfg.bg
    property int session: 0
    // theme.conf.user holds the desktop's colours
    Component.onCompleted: { for (const k of ["bg", "raised", "line", "text", "dim", "accent"]) if (/^#[0-9a-fA-F]{6}$/.test(config[k] ?? "")) Cfg[k] = config[k]; if (primaryScreen) (user.text ? pass : user).forceActiveFocus(); }
    property string hint: ""
    function login() { hint = "Checking"; sddm.login(user.text, pass.text, session); }

    // Plain Hyprland, not the uwsm variant
    Repeater { model: sessionModel; Item { required property string name; required property int index; Component.onCompleted: if (name === "Hyprland") root.session = index } }
    Connections {
        target: sddm
        function onLoginFailed() { root.hint = "That did not work. Try again."; pass.text = ""; pass.forceActiveFocus(); }
    }
    Repeater { model: ["Regular", "Medium", "Light"]; Item { required property string modelData; FontLoader { source: "Maerz-" + modelData + ".ttf" } } }

    ShaderEffect {
        id: dots
        anchors.fill: parent
        // The time of day, as on the desktop, so the hills go on where they are.
        property real time: { const d = new Date(); return d.getHours() * 3600 + d.getMinutes() * 60 + d.getSeconds() + d.getMilliseconds() / 1000; }
        property real dots: 1
        property real hills: 1
        property real rise: 1
        property real hover: 0
        property real ring: 9
        property size size: Qt.size(width, height)
        property point mouse: Qt.point(0, 0)
        property point drop: Qt.point(0, 0)
        property vector4d hole: primaryScreen ? Qt.vector4d(box.x - 30, box.y - 30, box.x + box.width + 30, box.y + box.height + 26) : Qt.vector4d(-9, -9, -9, -9)
        property color accent: Cfg.accent
        property color ground: Cfg.bg
        property color ink: Cfg.text
        fragmentShader: Qt.resolvedUrl("wall.frag.qsb")
        Timer { running: true; repeat: true; interval: 33; onTriggered: dots.time += 0.033 }
    }

    component Field: Rectangle {
        property alias text: input.text
        property alias input: input
        property string label
        width: 300; height: 46; radius: 10; color: Cfg.raised
        border.width: input.activeFocus ? 2 : 1; border.color: input.activeFocus ? Cfg.accent : Cfg.line
        function forceActiveFocus() { input.forceActiveFocus(); }
        Text { x: 14; anchors.verticalCenter: parent.verticalCenter; visible: !input.text; text: parent.label; color: Cfg.dim; font.family: "Maerz"; font.pixelSize: 16 }
        TextInput { id: input; anchors { fill: parent; leftMargin: 14; rightMargin: 14 } verticalAlignment: TextInput.AlignVCenter; clip: true
            color: Cfg.text; selectionColor: Cfg.accent; font.family: "Maerz"; font.pixelSize: 16; Accessible.name: parent.label; onAccepted: root.login() }
    }
    component Word: Text {
        signal clicked()
        color: spot.containsMouse ? Cfg.text : Cfg.dim; font.family: "Maerz"; font.pixelSize: 15
        Accessible.role: Accessible.Button; Accessible.name: text
        MouseArea { id: spot; anchors.fill: parent; anchors.margins: -8; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    Timer { id: tick; property date now: new Date(); running: true; repeat: true; interval: 1000; onTriggered: now = new Date() }
    Column {
        id: box
        visible: primaryScreen
        anchors.centerIn: parent
        spacing: 14
        DotText { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(tick.now, "HH:mm"); pitch: 11; mark: Cfg.accent }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.locale("en_GB").toString(tick.now, "dddd d MMMM"); color: Cfg.text; font.family: "Maerz"; font.weight: Font.Medium; font.pixelSize: 20; bottomPadding: 18 }
        Field { id: user; anchors.horizontalCenter: parent.horizontalCenter; label: "Name"; text: userModel.lastUser || (userModel.count === 1 ? userModel.data(userModel.index(0, 0), Qt.UserRole + 1) : ""); input.KeyNavigation.tab: pass.input }
        Field { id: pass; anchors.horizontalCenter: parent.horizontalCenter; label: "Password"; input.echoMode: TextInput.Password; input.passwordCharacter: "●"; input.KeyNavigation.tab: user.input }
        Text { anchors.horizontalCenter: parent.horizontalCenter; height: 20; text: keyboard.capsLock ? "Caps Lock is on" : root.hint; color: Cfg.dim; font.family: "Maerz"; font.pixelSize: 15 }
        Row { anchors.horizontalCenter: parent.horizontalCenter; spacing: 32
            Word { text: "Restart"; onClicked: sddm.reboot() }
            Word { text: "Turn off"; onClicked: sddm.powerOff() } }
    }
}
