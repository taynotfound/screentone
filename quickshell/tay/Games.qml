import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.UPower

// All installed games of Steam and Heroic, the last played first. Type to search.
Overlay {
    id: root
    name: "games"
    property var all: []
    property bool looked: false
    readonly property string query: input.text.trim().toLowerCase()
    readonly property var found: all.filter(g => !query || g.name.toLowerCase().includes(query))
    readonly property var pads: UPower.devices.values.filter(d => d.type === UPowerDeviceType.GamingInput)
    onShownChanged: if (shown) { input.text = ""; grid.currentIndex = 0; input.forceActiveFocus(); list.running = true; }
    function go(g) { if (!g) return; Ui.open = ""; Apps.start(g.run); }
    function size(b) { return b > 1e9 ? Math.round(b / 1e9) + " GB" : b > 0 ? Math.max(1, Math.round(b / 1e6)) + " MB" : ""; }
    Process {
        id: list
        command: ["python3", Quickshell.shellPath("games.py")]
        stdout: StdioCollector { onStreamFinished: { try { root.all = JSON.parse(text); } catch (e) { console.warn("games.py:", text); } root.looked = true; } }
    }
    card.width: Math.min(width - 80, 6 * 152 + 40); card.height: Math.min(height - 80, 720)
    card.x: (width - card.width) / 2; card.y: (height - card.height) / 2
    Icon { x: 22; y: 20; name: "game" }
    TextInput {
        id: input
        x: 58; width: parent.width - 58 - tools.width - 30; height: 64; verticalAlignment: Text.AlignVCenter; clip: true
        color: Cfg.text; selectionColor: Cfg.accent; font.family: "Maerz"; font.pixelSize: 20
        onTextChanged: grid.currentIndex = 0
        onAccepted: root.go(root.found[grid.currentIndex])
        Keys.onEscapePressed: Ui.open = ""
        Keys.onDownPressed: grid.moveCurrentIndexDown()
        Keys.onUpPressed: grid.moveCurrentIndexUp()
        Keys.onLeftPressed: e => { if (text) e.accepted = false; else grid.moveCurrentIndexLeft(); }
        Keys.onRightPressed: e => { if (text) e.accepted = false; else grid.moveCurrentIndexRight(); }
        Label { visible: !input.text; anchors.verticalCenter: parent.verticalCenter; text: "Play something"; color: Cfg.dim; font.pixelSize: 20 }
    }
    Row {
        id: tools
        anchors { right: parent.right; rightMargin: 20 } y: 15; spacing: 14
        Repeater {
            model: root.pads
            Label { required property var modelData; height: 34; verticalAlignment: Text.AlignVCenter; text: (modelData.model || "Controller") + " " + Math.round(modelData.percentage * 100) + "%"; color: modelData.percentage < 0.2 ? Cfg.accent : Cfg.dim; font.pixelSize: 14 }
        }
        Label { height: 34; verticalAlignment: Text.AlignVCenter; text: "Show FPS"; color: Cfg.dim; font.pixelSize: 14 }
        Switch { y: 4; key: "fps"; tip: "Show FPS" }
    }
    Rectangle { x: 1; y: 63; width: parent.width - 2; height: 1; color: Cfg.line }
    Label { visible: !root.found.length; anchors.centerIn: parent; color: Cfg.dim; text: !root.looked ? "Looking for games" : root.all.length ? "No game called that" : "No games yet. They show up here once Steam or Heroic has installed one." }
    GridView {
        id: grid
        x: 20; y: 76; width: parent.width - 40; height: parent.height - 84; clip: true; boundsBehavior: Flickable.StopAtBounds
        cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 150))); cellHeight: 262
        model: root.found
        delegate: Item {
            id: g
            required property var modelData
            required property int index
            readonly property bool cur: GridView.isCurrentItem
            width: grid.cellWidth; height: grid.cellHeight
            Accessible.role: Accessible.Button; Accessible.name: modelData.name
            Rectangle {
                x: 4; y: 4; width: parent.width - 8; height: 200; radius: Cfg.s.radius; color: Cfg.raised
                ClippingRectangle {
                    anchors.fill: parent; radius: parent.radius; color: "transparent"
                    Label { visible: art.status !== Image.Ready; anchors.fill: parent; anchors.margins: 12; text: g.modelData.name; wrapMode: Text.Wrap; elide: Text.ElideNone; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; color: Cfg.dim }
                    Image { id: art; anchors.fill: parent; source: g.modelData.cover; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 300 }
                }
                Rectangle { anchors.fill: parent; radius: parent.radius; color: "transparent"; border.width: g.cur ? 3 : 0; border.color: Cfg.accent }
            }
            Label { x: 6; y: 209; width: parent.width - 12; text: g.modelData.name; font.pixelSize: 14; font.weight: Font.Medium }
            Label { x: 6; y: 229; width: parent.width - 12; font.pixelSize: 12; color: g.modelData.wrong ? Cfg.accent : Cfg.dim; text: g.modelData.wrong || [root.size(g.modelData.size), g.modelData.slow ? "on a slow drive" : ""].filter(t => t).join(", ") || g.modelData.from }
            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: grid.currentIndex = g.index; onClicked: root.go(g.modelData) }
        }
    }
}
