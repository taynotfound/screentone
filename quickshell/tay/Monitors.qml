pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Where the monitors stand. Edits are a draft until Apply, and undo themselves unless kept.
// Kept values go to ~/.config/tay-shell/monitors.lua, which hyprland.lua runs.
Singleton {
    id: root
    property var list: []        // draft
    property var live: []        // what Hyprland does now
    property var before: null    // live state from before a trial
    property int left: 0         // seconds until a trial is undone
    property string picked: ""
    readonly property bool trying: left > 0
    readonly property bool dirty: JSON.stringify(list) !== JSON.stringify(live)
    readonly property var on: list.filter(m => m.on)

    function size(m) {
        const [w, h] = m.mode.split("@")[0].split("x").map(Number);
        return m.transform % 2 ? [h / m.scale, w / m.scale] : [w / m.scale, h / m.scale];
    }
    function get(name) { return list.find(m => m.name === name); }
    function edit(name, change, snap) {
        list = list.map(m => m.name === name ? Object.assign({}, m, change) : m);
        for (const m of on) place(m.name, m.x, m.y, false);   // sizes changed, so close gaps
    }
    // Puts a monitor at the nearest spot where it touches a neighbour and covers nobody.
    function place(name, x, y, snap) {
        const me = get(name), others = on.filter(m => m.name !== name), [w, h] = size(me);
        if (!me.on) return;
        let best = null;
        const near = (v, spots) => { if (snap) for (const s of spots) if (Math.abs(v - s) < 40) return s; return v; };
        const fit = (v, lo, hi) => Math.max(lo, Math.min(hi, v));
        for (const o of others) {
            const [ow, oh] = size(o);
            const cy = fit(near(y, [o.y, o.y + (oh - h) / 2, o.y + oh - h]), o.y - h + 100, o.y + oh - 100);
            const cx = fit(near(x, [o.x, o.x + (ow - w) / 2, o.x + ow - w]), o.x - w + 100, o.x + ow - 100);
            for (const [px, py] of [[o.x - w, cy], [o.x + ow, cy], [cx, o.y - h], [cx, o.y + oh]]) {
                if (others.some(q => { const [qw, qh] = size(q); return px < q.x + qw - 1 && px + w > q.x + 1 && py < q.y + qh - 1 && py + h > q.y + 1; })) continue;
                const d = Math.hypot(px - x, py - y);
                if (!best || d < best.d) best = { d: d, x: px, y: py };
            }
        }
        if (!best) best = others.length ? { x: me.x, y: me.y } : { x: 0, y: 0 };
        let next = list.map(m => m.name === name ? Object.assign({}, m, { x: Math.round(best.x), y: Math.round(best.y) }) : m);
        const used = next.filter(m => m.on), mx = Math.min(...used.map(m => m.x)), my = Math.min(...used.map(m => m.y));
        list = next.map(m => m.on ? Object.assign({}, m, { x: m.x - mx, y: m.y - my }) : m);
    }
    function rules(l) {
        return l.map(m => m.on
            ? `hl.monitor({ output = "${m.name}", mode = "${m.mode}", position = "${m.x}x${m.y}", scale = ${m.scale}, transform = ${m.transform}, disabled = false })`
            : `hl.monitor({ output = "${m.name}", disabled = true })`);
    }
    function push(l) { Quickshell.execDetached(["hyprctl", "eval", rules(l).join("; ")]); }
    function apply() { before = live; push(list); left = 15; }
    function keep() { left = 0; before = null; file.setText("-- Written by Settings, Screens.\n" + rules(list).join("\n") + "\n"); look.restart(); }
    function undo() { left = 0; if (before) push(before); before = null; look.restart(); }
    function refresh() { if (!ask.running) ask.running = true; }
    Timer { interval: 1000; repeat: true; running: root.trying; onTriggered: if (root.left === 1) root.undo(); else root.left--; }
    Timer { id: look; interval: 1200; onTriggered: root.refresh() }
    Component.onCompleted: refresh()
    Connections { target: Quickshell; function onScreensChanged() { if (!root.trying) look.restart(); } }
    FileView { id: file; path: Cfg.home + "/.config/tay-shell/monitors.lua"; printErrors: false; atomicWrites: true }
    Process {
        id: ask
        command: ["hyprctl", "monitors", "all", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (root.trying) return;
                let got; try { got = JSON.parse(text); } catch (e) { return; }
                root.live = got.filter(m => m.mirrorOf === "none").map(m => {
                    const modes = [...new Set(m.availableModes.map(x => x.replace("Hz", "")))], want = m.refreshRate;
                    const same = modes.filter(x => x.startsWith(m.width + "x" + m.height + "@")).sort((a, b) => Math.abs(a.split("@")[1] - want) - Math.abs(b.split("@")[1] - want));
                    return { name: m.name, label: `${m.make.split(" ")[0]} ${m.model}`, modes: modes, mode: same[0] ?? modes[0] ?? "1920x1080@60", x: m.x, y: m.y, scale: Number(m.scale.toFixed(2)), transform: m.transform, on: !m.disabled };
                }).sort((a, b) => a.name.localeCompare(b.name));
                root.list = root.live;
                if (!root.get(root.picked)) root.picked = (root.get(Cfg.s.mainScreen) ?? root.list[0])?.name ?? "";
            }
        }
    }
    // The place where the picked monitor meets its neighbour, for the line across both.
    readonly property var line: {
        const a = get(picked), b = on.find(m => m.name !== picked);
        if (!a?.on || !b) return null;
        const [aw, ah] = size(a), [bw, bh] = size(b);
        const y0 = Math.max(a.y, b.y), y1 = Math.min(a.y + ah, b.y + bh), x0 = Math.max(a.x, b.x), x1 = Math.min(a.x + aw, b.x + bw);
        return y1 > y0 ? { across: true, from: y0, to: y1 } : { across: false, from: x0, to: x1 };
    }
}
