import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Alt+Tab: windows as live pictures, the last used one first. Letting go of Alt goes there.
Overlay {
    id: root
    name: "switcher"
    property var recent: []    // addresses, last used first
    property var list: []
    property int sel: 0
    property bool late: false  // a quick tap switches without showing anything
    readonly property int tile: Math.max(150, Math.min(300, (width - 80) / Math.max(1, Math.min(list.length, 6)) - 12))
    Connections { target: Hyprland; function onActiveToplevelChanged() { const a = Hyprland.activeToplevel?.address; if (a) root.recent = [a, ...root.recent.filter(x => x !== a)].slice(0, 60); } }
    function step(d) {
        if (!shown) {
            const rank = t => { const i = recent.indexOf(t.address); return i < 0 ? 999 : i; };
            list = Hyprland.toplevels.values.filter(t => t.wayland && (t.workspace?.id ?? 0) > 0 && !/^Pinned picture /.test(t.title)).sort((a, b) => rank(a) - rank(b));
            if (!list.length) return;
            sel = 0; late = false; Ui.toggle("switcher", Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)); wait.restart();
        }
        sel = (sel + d + list.length) % list.length;
    }
    function go() { if (!shown) return; const t = list[sel]; Ui.open = ""; if (t) Ui.hypr('hl.dsp.focus({ window = "address:0x' + t.address.replace(/^0x/, "") + '" })'); }
    onShownChanged: if (shown) keys.forceActiveFocus(); else list = []
    Timer { id: wait; interval: 110; onTriggered: root.late = true }
    GlobalShortcut { appid: "tay"; name: "next"; description: "Next window"; onPressed: root.step(1) }
    GlobalShortcut { appid: "tay"; name: "prev"; description: "Previous window"; onPressed: root.step(-1) }
    GlobalShortcut { appid: "tay"; name: "switch"; description: "Go to the chosen window"; onPressed: root.go() }

    card.opacity: late ? 1 : 0
    card.width: grid.width + 28; card.height: grid.height + 28
    card.x: (width - card.width) / 2; card.y: (height - card.height) / 2
    Item {
        id: keys
        anchors.fill: parent; focus: true
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Escape) Ui.open = "";
            else if (e.key === Qt.Key_Right || e.key === Qt.Key_Down) root.step(1);
            else if (e.key === Qt.Key_Left || e.key === Qt.Key_Up) root.step(-1);
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) root.go();
            else return;
            e.accepted = true;
        }
    }
    Grid {
        id: grid
        x: 14; y: 14; spacing: 10; columns: Math.min(root.list.length, 6)
        Repeater {
            model: root.list.length
            Rectangle {
                id: win
                required property int index
                readonly property var one: root.list[index] ?? null
                width: root.tile; height: Math.round(root.tile * 0.62) + 40
                radius: Math.max(0, Cfg.s.radius - 3); color: root.sel === index ? Cfg.line : Cfg.raised
                border.width: root.sel === index ? 2 : 0; border.color: Cfg.accent
                Item {
                    x: 8; y: 8; width: parent.width - 16; height: parent.height - 50
                    ScreencopyView { anchors.centerIn: parent; constraintSize: Qt.size(parent.width, parent.height); captureSource: root.shown ? win.one?.wayland ?? null : null; live: root.shown && Cfg.motion }
                }
                AppIcon { x: 10; y: parent.height - 32; appId: win.one?.wayland?.appId ?? ""; size: 22 }
                Label { x: 40; y: parent.height - 31; width: parent.width - 50; text: win.one?.title ?? ""; font.pixelSize: 14 }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.sel = win.index; root.go(); } }
            }
        }
    }
}
