pragma Singleton
import QtQuick
import Quickshell

// Kitchen timers, set from the launcher: "timer 10 tea".
// shortcut: they live in memory only, save them to disk if someone loses one to a shell restart
Singleton {
    id: root
    property var list: []   // { end, label }, soonest first
    property double now: Date.now()
    readonly property var first: list[0] ?? null
    // "10", "5m", "1h30", "90s" and then a name. Returns null when it is not a time.
    function parse(t) {
        const m = t.match(/^(?:(\d+)\s*h(?:ours?|r)?\s*)?(?:(\d+)\s*(s(?:ec(?:onds?)?)?|m(?:in(?:utes?)?)?)?)?(?:\s+(.*))?$/i);
        if (!m || (!m[1] && !m[2])) return null;
        const s = Number(m[1] ?? 0) * 3600 + Number(m[2] ?? 0) * (/^s/i.test(m[3] ?? "") ? 1 : 60);
        return s > 0 && s <= 86400 ? { seconds: s, label: (m[4] ?? "").trim() } : null;
    }
    // done: runs at the end instead of the ringing. Returns the timer.
    function add(seconds, label, done) { now = Date.now(); const t = { end: now + seconds * 1000, label: label || "Timer", done: done ?? null }; list = [...list, t].sort((a, b) => a.end - b.end); return t; }
    function drop(t) { list = list.filter(x => x !== t); }
    function left(t) { const s = Math.max(0, Math.ceil((t.end - now) / 1000)), p = n => String(n).padStart(2, "0"); return s >= 3600 ? Math.floor(s / 3600) + ":" + p(Math.floor(s % 3600 / 60)) + ":" + p(s % 60) : Math.floor(s / 60) + ":" + p(s % 60); }
    Timer {
        running: root.list.length > 0; repeat: true; interval: 500
        onTriggered: {
            root.now = Date.now();
            for (const t of root.list.filter(x => x.end <= root.now)) {
                root.drop(t);
                if (t.done) { t.done(); continue; }
                Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "Timer", t.label, "Time is up"]);
                Sfx.play("timer", "", true);
            }
        }
    }
}
