import QtQuick
import Quickshell
import Quickshell.Io

// Clipboard history from cliphist, newest first. Enter copies, Delete forgets.
Overlay {
    id: root
    name: "clipboard"
    property var entries: []   // { id, text }
    readonly property string query: input.text.trim().toLowerCase()
    readonly property var results: query ? entries.filter(e => e.text.toLowerCase().includes(query)) : entries
    readonly property int rows: Math.min(8, results.length)
    onShownChanged: if (shown) { input.text = ""; entries = []; list.currentIndex = 0; read.running = true; input.forceActiveFocus(); }
    function copy(e) { if (!e) return; Ui.open = ""; Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy', "sh", e.id]); }
    function forget(e) {
        if (!e) return;
        const at = list.currentIndex;
        Quickshell.execDetached(["sh", "-c", 'printf "%s\\t\\n" "$1" | cliphist delete', "sh", e.id]);
        entries = entries.filter(x => x !== e);
        list.currentIndex = Math.max(0, Math.min(at, results.length - 1));
    }
    function clean(t) {
        const pic = t.match(/^\[\[ binary data (.+?) (\w+) (\d+)x(\d+) \]\]$/);
        return pic ? "Picture, " + pic[3] + " × " + pic[4] + ", " + pic[1] : t.trim().replace(/\s+/g, " ");
    }
    Process {
        id: read
        command: ["cliphist", "list"]
        stdout: StdioCollector { onStreamFinished: root.entries = text.split("\n").filter(l => l.includes("\t")).slice(0, 200).map(l => { const i = l.indexOf("\t"); return { id: l.slice(0, i), text: root.clean(l.slice(i + 1)) }; }) }
    }

    card.width: 620
    card.height: 64 + (rows ? rows * 44 + 12 : 52) + 36
    card.x: (width - card.width) / 2
    card.y: height * 0.2

    TextInput {
        id: input
        x: 22; width: parent.width - 44; height: 64; verticalAlignment: Text.AlignVCenter
        color: Cfg.text; selectionColor: Cfg.accent; font.family: "Maerz"; font.pixelSize: 20; clip: true
        Accessible.name: "Search the clipboard"
        onTextChanged: list.currentIndex = 0
        onAccepted: root.copy(root.results[list.currentIndex])
        Keys.onEscapePressed: Ui.open = ""
        Keys.onDownPressed: list.incrementCurrentIndex()
        Keys.onUpPressed: list.decrementCurrentIndex()
        Keys.onTabPressed: list.incrementCurrentIndex()
        Keys.onDeletePressed: root.forget(root.results[list.currentIndex])
        cursorDelegate: Rectangle { width: 10; color: Cfg.accent; opacity: 0.85; visible: input.cursorVisible }
        Label { visible: !input.text; anchors.verticalCenter: parent.verticalCenter; x: 16; text: "Copied before"; color: Cfg.dim; font.pixelSize: 20 }
    }
    Rectangle { x: 1; y: 63; width: parent.width - 2; height: 1; color: Cfg.line }
    Label { visible: !root.rows; x: 22; y: 64; height: 52; verticalAlignment: Text.AlignVCenter; text: root.query ? "Nothing copied like that" : "Nothing copied yet"; color: Cfg.dim }
    ListView {
        id: list
        x: 6; y: 70; width: parent.width - 12; height: root.rows * 44; clip: true; boundsBehavior: Flickable.StopAtBounds
        model: root.results
        delegate: Rectangle {
            required property var modelData
            required property int index
            width: list.width; height: 44; radius: Math.max(0, Cfg.s.radius - 5); color: ListView.isCurrentItem ? Cfg.line : "transparent"
            Label { x: 16; width: parent.width - 32; anchors.verticalCenter: parent.verticalCenter; text: parent.modelData.text }
            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: list.currentIndex = parent.index; onClicked: root.copy(parent.modelData) }
        }
    }
    Label { x: 22; anchors.bottom: parent.bottom; anchors.bottomMargin: 12; text: "Enter copies, Delete forgets"; color: Cfg.dim; font.pixelSize: 13 }
}
