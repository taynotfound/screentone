pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The Echo in the room, through the echo-assistant server on this PC. Without its key file nothing is ever asked.
Singleton {
    id: root
    property bool there: false
    property bool refused: false   // wrong key: asking again would lock this PC out of the server
    property var player: ({})
    property real volume: 0
    property string note: ""
    readonly property bool busy: ["playing", "paused", "buffering"].includes(player.state)
    readonly property bool watched: Ui.open === "panel"
    onWatchedChanged: if (watched) { note = ""; look(); }

    FileView { id: key; path: Quickshell.env("HOME") + "/.config/echo-assistant/echo.key"; printErrors: false }
    Timer { running: root.watched && root.there; repeat: true; interval: 3000; onTriggered: root.ask("GET", "player", null, d => root.player = d) }

    function ask(method, path, body, done) {
        const k = key.text().trim();
        if (!k || refused) return;
        const r = new XMLHttpRequest();
        r.onreadystatechange = () => {
            if (r.readyState !== XMLHttpRequest.DONE) return;
            if (r.status === 401) refused = true;
            if (r.status === 200) { if (done) done(JSON.parse(r.responseText)); }
            else if (method === "GET") there = false;
            else note = r.status === 503 ? "The Echo is offline" : "That did not work";
        };
        r.open(method, "http://127.0.0.1:8765/v1/" + path);
        r.setRequestHeader("Authorization", "Bearer " + k);
        r.setRequestHeader("Content-Type", "application/json");
        r.send(body ? JSON.stringify(body) : undefined);
    }
    function look() {
        ask("GET", "settings", null, d => { there = !!d.device; volume = (d.device?.values.volume ?? 0) / 100; });
        ask("GET", "player", null, d => player = d);
    }
    function media(action) {
        ask("POST", "push", { type: "media", action: action }, () => player = Object.assign({}, player, { state: { pause: "paused", resume: "playing", stop: "stopped" }[action] }));
    }
    function setVolume(v) { volume = v; later.restart(); }
    Timer { id: later; interval: 150; onTriggered: root.ask("PUT", "settings/device", { volume: Math.round(root.volume * 100) }) }

    // Shown on its screen now, and read out as a reminder, which the Echo starts at a full minute.
    function minute(now) { return Qt.formatTime(new Date(now + (now % 60000 > 55000 ? 120000 : 60000)), "HH:mm"); }
    function say(text) {
        const t = text.trim();
        if (!t) return;
        ask("POST", "push", { type: "notify", text: t });
        ask("POST", "alarms", { kind: "reminder", label: t, time: minute(Date.now()) }, () => note = "Shown now, read out within a minute");
    }
}
