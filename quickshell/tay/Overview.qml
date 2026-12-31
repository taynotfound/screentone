import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Every workspace at a glance, with live windows. Click to go there, drag a window to move it, 1 to 9 jump.
Overlay {
    id: root
    name: "overview"
    property int sel: 0
    readonly property var spaces: {
        if (!shown) return [];
        const have = Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor?.name !== "Virtual-Echo").sort((a, b) => a.id - b.id);
        let free = 1;
        while (have.some(w => w.id === free)) free++;
        return [...have.map(w => ({ id: w.id, ws: w })), { id: free, ws: null }].sort((a, b) => a.id - b.id);
    }
    readonly property int cols: Math.min(spaces.length, spaces.length > 4 ? Math.ceil(spaces.length / 2) : 4)
    readonly property int rows: Math.ceil(spaces.length / Math.max(1, cols))
    readonly property int tile: Math.max(120, Math.min(440, (width - 120) / Math.max(1, cols) - 14, (height - 160) / Math.max(1, rows) * 16 / 9 - 60))
    onShownChanged: if (shown) { Hyprland.refreshToplevels(); keys.forceActiveFocus(); sel = Math.max(0, spaces.findIndex(s => s.id === Hyprland.focusedWorkspace?.id)); }
    function next(d) { sel = (sel + d + spaces.length) % spaces.length; }
    function go(id) { Ui.open = ""; Ui.hypr("hl.dsp.focus({ workspace = " + id + " })"); }
    function move(win, id) { Ui.hypr('hl.dsp.window.move({ workspace = ' + id + ', window = "address:0x' + win.address.replace(/^0x/, "") + '", follow = false })'); again.restart(); }
    Timer { id: again; interval: 120; onTriggered: Hyprland.refreshToplevels() }

    card.width: grid.width + 36; card.height: grid.height + 66
    card.x: (width - card.width) / 2; card.y: (height - card.height) / 2

    Item {
        id: keys
        anchors.fill: parent; focus: true
        Keys.onEscapePressed: Ui.open = ""
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) root.next(1);
            else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab) root.next(-1);
            else if (e.key === Qt.Key_Down || e.key === Qt.Key_Up) { const to = root.sel + (e.key === Qt.Key_Down ? root.cols : -root.cols); if (to >= 0 && to < root.spaces.length) root.sel = to; }
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) root.go(root.spaces[root.sel].id);
            else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9) root.go(e.key - Qt.Key_0);
            else return;
            e.accepted = true;
        }
    }
    Grid {
        id: grid
        x: 18; y: 18; columns: root.cols; spacing: 14
        Repeater {
            id: tiles
            model: root.spaces
            Rectangle {
                id: space
                required property var modelData
                required property int index
                readonly property var mon: modelData.ws?.monitor ?? Hyprland.focusedMonitor
                readonly property real wide: mon ? mon.width / mon.scale : 1920
                readonly property real high: mon ? mon.height / mon.scale : 1080
                readonly property real k: Math.min(width / wide, (height - 34) / high)
                width: root.tile; height: Math.round(root.tile * 9 / 16) + 34
                z: held ? 5 : 0
                property bool held: false
                radius: Math.max(0, Cfg.s.radius - 3); color: spot.containsMouse ? Cfg.line : Cfg.raised
                border.width: root.sel === index ? 2 : 0; border.color: Cfg.accent
                MouseArea { id: spot; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: root.sel = space.index; onClicked: root.go(space.modelData.id) }
                DotText { x: 12; y: 10; text: String(space.modelData.id); pitch: 2.2; fill: 0.84; on: space.modelData.ws?.active ? Cfg.accent : Cfg.text }
                Label { anchors { right: parent.right; rightMargin: 12 } y: 8; text: space.modelData.ws ? (space.mon?.name ?? "") : "New"; color: Cfg.dim; font.pixelSize: 13 }
                Item {
                    id: area
                    x: (parent.width - width) / 2; y: 32; width: space.wide * space.k; height: space.high * space.k
                    Repeater {
                        model: space.modelData.ws?.toplevels ?? null
                        Rectangle {
                            id: win
                            required property var modelData
                            readonly property var ipc: modelData.lastIpcObject
                            readonly property real homeX: ((ipc?.at?.[0] ?? 0) - (space.mon?.x ?? 0)) * space.k
                            readonly property real homeY: ((ipc?.at?.[1] ?? 0) - (space.mon?.y ?? 0)) * space.k
                            visible: !!ipc?.size
                            x: homeX; y: homeY; width: Math.max(8, (ipc?.size?.[0] ?? 0) * space.k); height: Math.max(8, (ipc?.size?.[1] ?? 0) * space.k)
                            color: Cfg.bg; radius: 4; border.width: 1; border.color: hand.containsMouse ? Cfg.accent : Cfg.line; clip: true
                            opacity: hand.drag.active ? 0.8 : 1
                            ScreencopyView { anchors.fill: parent; anchors.margins: 1; captureSource: root.shown ? win.modelData.wayland : null; live: root.shown }
                            Rectangle {
                                anchors { left: parent.left; bottom: parent.bottom; margins: 6 } visible: win.width > 60 && win.height > 50
                                width: 32; height: 32; radius: Math.min(Cfg.s.radius, 9); color: Cfg.bg; border.width: 1; border.color: Cfg.line
                                AppIcon { anchors.centerIn: parent; appId: win.modelData.wayland?.appId ?? ""; size: 22 }
                            }
                            MouseArea {
                                id: hand
                                anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                drag.target: win; drag.threshold: 6
                                onEntered: root.sel = space.index
                                onPressed: space.held = true
                                onReleased: m => {
                                    space.held = false;
                                    if (!drag.active) return;
                                    const p = hand.mapToItem(grid, m.x, m.y), to = grid.childAt(p.x, p.y);
                                    win.x = Qt.binding(() => win.homeX); win.y = Qt.binding(() => win.homeY);
                                    if (to?.modelData && to !== space) root.move(win.modelData, to.modelData.id);
                                }
                                onClicked: { Ui.open = ""; Ui.hypr('hl.dsp.focus({ window = "address:0x' + win.modelData.address.replace(/^0x/, "") + '" })'); }
                            }
                        }
                    }
                }
            }
        }
    }
    Label { x: 20; anchors.bottom: parent.bottom; anchors.bottomMargin: 13; text: "Drag a window to move it. Number keys jump."; color: Cfg.dim; font.pixelSize: 13 }
}
