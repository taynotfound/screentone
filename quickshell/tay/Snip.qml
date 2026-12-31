pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Screenshot tool: freezes the screens, then SnipScreen lets you pick an area and draw on it.
Singleton {
    id: root
    property bool on: false
    property string dir: ""         // this round's frozen screens
    property var windows: []        // what can be picked with a click, topmost first
    property string at: ""          // screen the mouse is on
    property string where: ""       // screen the selection is on
    property rect sel: Qt.rect(0, 0, 0, 0)
    readonly property bool has: sel.width > 0 && sel.height > 0
    property string tool: ""        // empty: choose, move and resize the area
    property color ink: Cfg.accent
    property var marks: []
    property var pins: []           // pictures that stay on the screen
    signal finish(string how)       // copy, save, pin, text

    function start() {
        if (on) { close(); return; }
        if (grab.running) return;
        Ui.open = ""; dir = Quickshell.env("XDG_RUNTIME_DIR") + "/tay-snip/" + Date.now();
        grab.running = true;
    }
    function close() { on = false; tool = ""; marks = []; sel = Qt.rect(0, 0, 0, 0); where = ""; Quickshell.execDetached(["rm", "-rf", dir]); }
    function add(m) { marks = [...marks, m]; }
    function undo() { marks = marks.slice(0, -1); }
    function pick(screen, x, y, w, h) { where = screen; sel = Qt.rect(x, y, w, h); }
    readonly property int nextNumber: marks.filter(m => m.kind === "number").length + 1

    Component.onCompleted: Quickshell.execDetached(["sh", "-c", "rm -f \"$XDG_RUNTIME_DIR\"/tay-pin-*"])   // pins do not survive a restarted shell
    Process {
        id: grab
        command: ["sh", "-c", 'umask 077; d=$1; shift; rm -rf "${d%/*}"; mkdir -p "$d" || exit 1; for s; do grim -o "$s" -t ppm "$d/$s.ppm" & done; wait; printf "[%s,%s,%s]" "$(hyprctl clients -j)" "$(hyprctl monitors -j)" "$(hyprctl cursorpos -j)"',
            "sh", root.dir, ...Quickshell.screens.map(s => s.name)]
        stdout: StdioCollector {
            onStreamFinished: {
                let c, m, p;
                try { [c, m, p] = JSON.parse(text); } catch (e) { Quickshell.execDetached(["notify-send", "-a", "Screenshot", "The screenshot did not work", "Is grim installed?"]); return; }
                const seen = [...m.map(x => x.activeWorkspace.id), ...m.map(x => x.specialWorkspace.id)].filter(Boolean);
                root.windows = c.filter(w => w.mapped && !w.hidden && seen.includes(w.workspace.id)).sort((a, b) => (b.fullscreen > 0) - (a.fullscreen > 0) || b.floating - a.floating || a.focusHistoryID - b.focusHistoryID)
                    .map(w => ({ x: w.at[0], y: w.at[1], w: w.size[0], h: w.size[1], title: w.title }));
                root.at = (Quickshell.screens.find(s => p.x >= s.x && p.x < s.x + s.width && p.y >= s.y && p.y < s.y + s.height) ?? Quickshell.screens[0]).name;
                root.on = true;
            }
        }
    }
    // how: copied (no file kept), shot (copied and saved) or saved. The message opens or saves it.
    function keep(file, how) {
        Sfx.play("shutter", "soundKeys", true);
        Quickshell.execDetached(["bash", Quickshell.shellPath("tools.sh"), how, file]);
    }
    function pin(file, x, y, w, h) { pins = [...pins, { file: file, x: x, y: y, w: w, h: h, id: Date.now() }]; }
    function unpin(p) { pins = pins.filter(q => q.id !== p.id); Quickshell.execDetached(["rm", "-f", p.file]); }
}
