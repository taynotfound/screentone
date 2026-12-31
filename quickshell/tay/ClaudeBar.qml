import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// Claude: talk or type at the top of the screen. Never takes the keyboard while Claude is working.
PanelWindow {
    id: root
    readonly property var s: Claude.s
    readonly property bool asking: !!s.ask
    visible: Claude.open
    screen: Quickshell.screens.find(x => x.name === Claude.where) ?? Ui.mainScreen
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "tay-claude"
    WlrLayershell.keyboardFocus: Claude.typing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusiveZone: 0
    anchors.top: true
    margins.top: 10
    implicitWidth: 560; implicitHeight: 620
    color: "transparent"
    mask: Region { item: card }

    component Act: Tap {
        id: act
        property string text
        property bool strong: false
        implicitWidth: lab.implicitWidth + 34; implicitHeight: 38; tip: text
        color: strong ? (hovered ? Qt.lighter(Cfg.accent, 1.12) : Cfg.accent) : hovered ? Cfg.line : Cfg.raised
        Label { id: lab; anchors.centerIn: parent; text: act.text; color: act.strong ? Cfg.bg : Cfg.text; font.weight: act.strong ? Font.DemiBold : Font.Medium }
    }

    Rectangle {
        id: card
        width: parent.width; height: col.implicitHeight + 20
        color: Cfg.bg; radius: Cfg.s.radius; border.width: 1; border.color: root.asking || Claude.typing ? Cfg.accent : Cfg.line
        Behavior on height { NumberAnimation { duration: Cfg.ms; easing.type: Easing.OutCubic } }
        clip: true
        HoverHandler { onHoveredChanged: Claude.hovered = hovered }

        ColumnLayout {
            id: col
            x: 14; y: 10; width: parent.width - 28; spacing: 10

            RowLayout {
                spacing: 12
                DotWave { mode: root.s.state; level: Claude.level }
                Item {
                    Layout.fillWidth: true; implicitHeight: 40
                    TextInput {
                        id: field
                        visible: Claude.typing; anchors.fill: parent; verticalAlignment: Text.AlignVCenter; clip: true
                        color: Cfg.text; selectionColor: Cfg.accent; font.family: "Maerz"; font.pixelSize: 17
                        Accessible.name: "Ask Claude"
                        onVisibleChanged: if (visible) { text = ""; forceActiveFocus(); }
                        onAccepted: Claude.ask(text)
                        Keys.onEscapePressed: Claude.close()
                        Label { visible: !field.text; anchors.verticalCenter: parent.verticalCenter; text: "Ask Claude"; color: Cfg.dim; font.pixelSize: 17 }
                    }
                    Label {
                        visible: !Claude.typing; width: parent.width; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 16
                        color: root.s.heard ? Cfg.text : Cfg.dim
                        // While you talk, the newest words matter most.
                        elide: root.s.state === "listening" ? Text.ElideLeft : Text.ElideRight
                        text: root.s.heard || (root.s.state === "listening" ? "Listening" : root.s.voice === "loading" ? "Getting the voice ready" : "Click here to type")
                        MouseArea { anchors.fill: parent; enabled: !Claude.busy; cursorShape: Qt.IBeamCursor; onClicked: { Claude.stop(); Claude.typing = true; } }
                    }
                }
                Tap { visible: !Claude.busy; tip: root.s.state === "listening" ? "Send" : "Talk"; active: root.s.state === "listening"; onClicked: Claude.talk(); Icon { anchors.centerIn: parent; name: "mic"; size: 24 } }
                Act { visible: Claude.busy; text: "Stop"; onClicked: Claude.stop() }
                Tap { tip: "Close"; onClicked: Claude.close(); Icon { anchors.centerIn: parent; name: "close"; size: 20 } }
            }

            Label { visible: !!root.s.step && !root.asking; Layout.fillWidth: true; text: root.s.step; color: Cfg.accent; font.family: "Maerz Mono"; font.pixelSize: 13 }

            Flickable {
                id: view
                visible: !!root.s.answer; Layout.fillWidth: true; implicitHeight: Math.min(ans.implicitHeight, 260); contentHeight: ans.implicitHeight; clip: true; boundsBehavior: Flickable.StopAtBounds
                onContentHeightChanged: if (Claude.busy) contentY = Math.max(0, contentHeight - height)
                TextEdit { id: ans; width: view.width; text: root.s.answer.trim(); readOnly: true; selectByMouse: true; wrapMode: Text.Wrap; textFormat: TextEdit.PlainText; color: Cfg.text; selectionColor: Cfg.accent; font.family: "Maerz"; font.pixelSize: 16 }
            }

            // A question to you. Only the mouse can answer it; the helper runs one tool at a time, so Claude cannot click it.
            ColumnLayout {
                visible: root.asking; Layout.fillWidth: true; spacing: 10
                Label { Layout.fillWidth: true; text: root.s.ask?.title ?? ""; wrapMode: Text.Wrap; elide: Text.ElideNone; font.pixelSize: 17; font.weight: Font.DemiBold }
                Rectangle {
                    visible: !!root.s.ask?.detail; Layout.fillWidth: true; implicitHeight: Math.min(det.implicitHeight, 150) + 20; color: Cfg.raised; radius: Math.max(0, Cfg.s.radius - 3)
                    Flickable { anchors.fill: parent; anchors.margins: 10; contentHeight: det.implicitHeight; clip: true; boundsBehavior: Flickable.StopAtBounds
                        Label { id: det; width: parent.width; text: root.s.ask?.detail ?? ""; wrapMode: Text.WrapAnywhere; elide: Text.ElideNone; font.family: root.s.ask?.kind === "command" ? "Maerz Mono" : "Maerz"; font.pixelSize: 14 } }
                }
                RowLayout { spacing: 8; Item { Layout.fillWidth: true } Act { text: "No"; onClicked: Claude.answer(false) } Act { text: root.s.ask?.kind === "confirm" ? "Yes" : "Allow"; strong: true; onClicked: Claude.answer(true) } }
            }

            RowLayout { visible: root.s.state === "paused"; Item { Layout.fillWidth: true } Act { text: "Continue"; strong: true; onClicked: Claude.send({ do: "continue" }) } }

            RowLayout {
                visible: !!root.s.error; spacing: 10
                Label { Layout.fillWidth: true; text: root.s.error; wrapMode: Text.Wrap; elide: Text.ElideNone }
                Act { visible: root.s.login; text: "Log in"; strong: true; onClicked: { Ui.sh("kitty sh -c 'claude auth login; echo; echo Press Enter to close; read x'"); Claude.close(); } }
            }
        }
    }
}
