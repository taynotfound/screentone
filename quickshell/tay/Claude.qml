pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Link to the Claude helper (~/.local/share/tay-claude/app). Started on first use.
Singleton {
    id: root
    property bool open: false
    property bool typing: false
    property string where: ""
    onOpenChanged: if (open) where = Hyprland.focusedMonitor?.name ?? ""
    property var s: ({ state: "idle", heard: "", answer: "", step: "", error: "", login: false, ask: null, marks: [], voice: "off" })
    property real level: 0
    property var queue: []
    readonly property bool busy: ["thinking", "acting", "asking", "paused"].includes(s.state)
    readonly property string dir: Cfg.home + "/.local/share/tay-claude"

    function send(m) {
        if (helper.up) helper.write(JSON.stringify(m) + "\n");
        else { queue.push(m); helper.running = true; }
    }
    function talk() { typing = false; open = true; send({ do: "talk" }); }
    function type() { open = true; typing = true; }
    function ask(text) { if (!text.trim()) return; typing = false; send({ do: "send", text: text }); }
    function answer(yes) { send({ do: "answer", yes: yes }); }
    function stop() { send({ do: "stop" }); }
    function close() { if (helper.running) { stop(); send({ do: "unmark" }); } typing = false; open = false; }
    readonly property var opt: ({ ask: Cfg.s.claudeAsk, speak: Cfg.s.claudeSpeak, follow: Cfg.s.claudeFollow, model: Cfg.s.claudeModel, voice: Cfg.s.claudeVoice, speed: Cfg.s.claudeSpeed })
    onOptChanged: if (helper.up) send({ do: "set", opt: opt })

    Process {
        id: helper
        property bool up: false
        command: [root.dir + "/venv/bin/python", "-u", root.dir + "/app/assistant.py"]
        stdinEnabled: true
        onStarted: { up = true; root.send({ do: "set", opt: root.opt }); for (const m of root.queue) root.send(m); root.queue = []; }
        onExited: code => { up = false; root.queue = []; root.s = Object.assign({}, root.s, { state: "idle", ask: null, marks: [], voice: "off", error: "The Claude helper stopped (" + code + "). Try again." }); }
        stdout: SplitParser {
            onRead: line => {
                let m; try { m = JSON.parse(line); } catch (e) { return console.warn("claude helper:", line); }
                if (m.t === "level") root.level = m.v; else root.s = m;
            }
        }
        stderr: SplitParser { onRead: line => console.warn("claude helper:", line) }
    }
    // Esc twice stops everything, whatever window is in front.
    GlobalShortcut {
        appid: "tay"; name: "esc"; description: "Twice: stop Claude"
        property double last: 0
        onPressed: { const now = Date.now(); if (root.open && now - last < 800) { if (root.busy || root.s.state !== "idle") root.send({ do: "esc" }); else root.close(); last = 0; } else last = now; }
    }
    // An answer that was read fades away by itself.
    Timer { running: root.open && !root.typing && root.s.state === "idle" && !root.s.error && !root.hovered; interval: 25000; onTriggered: root.close() }
    property bool hovered: false
}
