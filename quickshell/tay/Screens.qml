pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Brightness of every monitor that supports DDC/CI, through ddcutil.
Singleton {
    id: root
    property var list: []        // { bus, name, level } with level 0 to 1
    property var todo: ({})      // newest wish per monitor; the cable is slow, so older ones are skipped
    signal changed()
    readonly property real level: list.length ? list[0].level : 0

    function set(bus, v) {
        v = Math.max(0, Math.min(1, v));
        list = list.map(m => m.bus === bus ? Object.assign({}, m, { level: v }) : m);
        todo[bus] = Math.round(v * list.find(m => m.bus === bus).max);
        next();
    }
    function step(d) { for (const m of list) set(m.bus, m.level + d); if (list.length) changed(); }
    function next() {
        const bus = Object.keys(todo)[0];
        if (put.running || bus === undefined) return;
        put.command = ["ddcutil", "--bus", bus, "--noverify", "setvcp", "10", String(todo[bus])];
        delete todo[bus];
        put.running = true;
    }
    function refresh() { if (!find.running && !put.running) find.running = true; }
    Component.onCompleted: refresh()
    Connections { target: Quickshell; function onScreensChanged() { later.restart(); } }
    Timer { id: later; interval: 3000; onTriggered: root.refresh() }

    Process { id: put; onExited: root.next() }
    Process {
        id: find
        // One line per monitor: bus, now, most, name
        command: ["sh", "-c", "command -v ddcutil >/dev/null || exit 0; ddcutil detect --brief 2>/dev/null | awk '/^Display/{ok=1} /^Invalid/{ok=0} ok&&/I2C bus:/{sub(/.*i2c-/,\"\");b=$0} ok&&/Monitor:/{sub(/.*Monitor: */,\"\");print b\" \"$0}' | while read -r b n; do v=$(ddcutil --bus \"$b\" getvcp 10 --brief 2>/dev/null | awk '$1==\"VCP\"&&$3==\"C\"{print $4,$5}'); [ -n \"$v\" ] && echo \"$b $v $n\"; done"]
        stdout: StdioCollector {
            onStreamFinished: root.list = text.trim().split("\n").filter(l => l).map(l => {
                const [bus, now, max, ...name] = l.split(" ");
                return { bus: bus, max: Number(max), level: Number(now) / Number(max), name: name.join(" ").split(":")[1] ?? "Monitor" };
            }).filter(m => m.max > 0)
        }
    }
}
