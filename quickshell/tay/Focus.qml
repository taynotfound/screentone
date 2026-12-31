pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Notifications

// Focus: for a while nothing pops up and the chosen apps are out of sight. A message at the end says what waited.
// Its timer is an ordinary one, so the bar shows it and Cancel in the quick panel ends it.
Singleton {
    id: root
    property var timer: null
    readonly property bool on: timer !== null
    property var missed: ({})   // how many notifications by app
    property var hidden: []     // { at, ws } windows to bring back
    readonly property var list: Timers.list
    onListChanged: if (timer && !list.includes(timer)) end()
    function toggle() { on ? Timers.drop(timer) : start(Cfg.s.focusMinutes); }
    function start(minutes) {
        if (on) return;
        missed = {};
        const wins = Hyprland.toplevels.values.filter(w => Cfg.s.focusHide.includes(id(w)) && w.workspace && w.workspace.id > 0);
        hidden = wins.map(w => ({ at: w.address, ws: w.workspace.id }));
        for (const h of hidden) move(h.at, '"special:focus"');
        timer = Timers.add(minutes * 60, "Focus", () => {});
    }
    function id(w) { const c = w.wayland?.appId ?? w.lastIpcObject?.class ?? ""; return Apps.entry(c)?.id ?? c; }
    function move(at, to) { Ui.hypr(`hl.dsp.window.move({ workspace = ${to}, follow = false, window = "address:0x${at}" })`); }
    function miss(n) { const k = Notes.key(n), m = Object.assign({}, missed); m[k] = (m[k] ?? 0) + 1; missed = m; }
    function end() {
        timer = null;
        for (const h of hidden) move(h.at, h.ws);
        hidden = [];
        const waited = Object.entries(missed).sort((a, b) => b[1] - a[1]), n = waited.reduce((s, w) => s + w[1], 0);
        Quickshell.execDetached(["notify-send", "-a", "Focus", "Focus is over", n ? (n === 1 ? "1 notification waited: " : n + " notifications waited: ") + waited.slice(0, 4).map(w => Notes.name(w[0]) + (w[1] > 1 ? " " + w[1] : "")).join(", ") : "Nothing happened meanwhile"]);
        if (n && Ui.open !== "panel") Notes.unread = Math.max(Notes.unread, n);
        Sfx.play("timer", "", true);
    }
    // Windows a crash or restart left out of sight come back to the workspace in use.
    Process {
        running: true; command: ["sh", "-c", "ws=$(hyprctl activeworkspace -j | jq .id); hyprctl clients -j | jq -c --argjson ws $ws '.[] | select(.workspace.name == \"special:focus\") | [.address[2:], $ws]'"]
        stdout: SplitParser { onRead: line => { const w = JSON.parse(line); root.move(w[0], w[1]); } }
    }
}
