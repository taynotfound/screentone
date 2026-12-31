pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Dictation (claude/dictate.py): hold Super+D and speak, or tap it and stop by pausing. The words go to the window in use.
Singleton {
    id: root
    property string state: "idle"   // idle, listening or writing
    property string text: ""
    property real level: 0
    property bool auto: false
    property double since: 0
    readonly property string dir: Cfg.home + "/.local/share/tay-claude"
    property bool there: false      // the speech model is installed
    property var queue: []
    FileView { id: model; path: root.dir + "/models/sherpa-onnx-nemo-parakeet-tdt-0.6b-v3-int8/tokens.txt"; preload: true; printErrors: false; onLoaded: root.there = true; onLoadFailed: root.there = false }
    function look() { model.reload(); }
    function send(w) { if (ear.up) ear.write(w + "\n"); else { queue.push(w); ear.running = true; } }
    function down() {
        if (state === "listening") return stop();   // tapped before: this tap ends it
        if (state !== "idle") return;
        if (!there) { look(); return Quickshell.execDetached(["notify-send", "-a", "Dictation", "Dictation needs its speech model", "Settings, Mouse and keys, Dictation downloads it."]); }
        since = Date.now(); auto = false; text = ""; state = "listening"; send("start");
    }
    function up() {
        if (state !== "listening" || auto) return;
        if (Date.now() - since < 400) { auto = true; send("auto"); } else stop();
    }
    function stop() { send("stop"); }
    function cancel() { if (state === "listening") send("cancel"); }
    Process {
        id: ear
        property bool up: false
        command: [root.dir + "/venv/bin/python", "-u", root.dir + "/app/dictate.py"]
        stdinEnabled: true
        onStarted: { up = true; for (const w of root.queue) write(w + "\n"); root.queue = []; }
        onExited: code => { up = false; root.queue = []; root.state = "idle"; if (code) Quickshell.execDetached(["notify-send", "-a", "Dictation", "Dictation stopped", "Try it again."]); }
        stdout: SplitParser {
            onRead: line => {
                let m; try { m = JSON.parse(line); } catch (e) { return console.warn("dictation:", line); }
                if (m.t === "level") root.level = m.v;
                else if (m.t === "text") root.text = m.v;
                else if (m.t === "state") root.state = m.v;
                else if (m.t === "error") Quickshell.execDetached(["notify-send", "-a", "Dictation", "Dictation does not work", m.text]);
                else if (m.t === "done" && m.v) Quickshell.execDetached(["wtype", "--", m.v + " "]);
            }
        }
    }
}
