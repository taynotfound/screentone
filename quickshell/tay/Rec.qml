pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Screen recording with wf-recorder. Drag an area or click a screen, then stop from the bar or with the same keys.
Singleton {
    id: root
    readonly property bool on: since > 0
    property double since: 0
    property double now: 0
    readonly property string time: { const s = Math.max(0, Math.floor((now - since) / 1000)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0"); }
    property var extra: []   // area and "gif", when the screenshot tool already knows them
    function toggle() { if (run.running) run.signal(15); else { extra = []; run.running = true; } }
    function start(area, gif) { if (run.running) return; extra = gif ? [area, "gif"] : [area]; run.running = true; }
    Timer { running: root.on; repeat: true; interval: 500; onTriggered: root.now = Date.now() }
    Process {
        id: run
        command: ["bash", Quickshell.shellPath("tools.sh"), "record", ...root.extra]
        stdout: SplitParser { onRead: l => { if (l === "started") root.now = root.since = Date.now(); else if (l === "ready") Sfx.play("record", "soundKeys"); } }
        onExited: { if (root.on) Sfx.play("recorded", "soundKeys"); root.since = 0; }
    }
}
