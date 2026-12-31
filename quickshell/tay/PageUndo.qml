import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Snapshots of the system. Every update makes one by itself.
ColumnLayout {
    id: root
    property var state: null   // { why } or { list }
    readonly property string script: Quickshell.shellPath("snapshots.sh")
    readonly property var all: state?.list ?? []
    spacing: 24
    function run(what, more) { act.command = ["bash", script, what, more ?? ""]; act.running = true; }
    // "pacman -Syu" and lists of packages in words
    function name(s) {
        const t = s.name.trim().replace(/^[\/\[].*/, "");   // the installer leaves names like /sbin/init
        if (/-S\w*u/.test(t)) return "Before an update";
        const m = t.match(/(?:pacman|paru|yay)\s.*?-(S|R|U)\S*\s+(?:-\S+\s+)*(.+)/);
        if (m) return (m[1] === "R" ? "Before removing " : "Before installing ") + m[2].replace(/\S*\/|\.pkg\.tar\S*/g, "");
        return t ? (s.own ? t : "Before: " + t) : "Snapshot " + s.n;
    }
    function when(s) { const d = new Date(s.date.replace(" ", "T")); return isNaN(d) ? s.date : Qt.formatDateTime(d, "dddd d MMMM, HH:mm"); }
    Process { id: look; running: true; command: ["bash", root.script, "list"]; stdout: StdioCollector { onStreamFinished: { try { root.state = JSON.parse(text); } catch (e) { root.state = { why: "none" }; } } } }
    Process { id: act; onExited: look.running = true }
    Group {
        visible: root.state?.why === "none"
        Line { text: "No snapshots on this PC"; sub: "They need the disk format btrfs and Snapper, as the Screentone installer sets them up." }
    }
    Group {
        visible: root.state?.why === "allow"
        note: "It asks for your password once. Going back always asks."
        Line { text: "This PC has snapshots"; sub: "Let yourself see them"; Btn { strong: true; text: "Show them"; onClicked: root.run("allow") } }
    }
    Group {
        visible: root.all.length > 0 || !!root.state?.list
        note: "Every update and every new app makes a snapshot first. Going back changes apps and system files, not your own files. If the PC does not even start, choose Snapshots in the boot menu."
        Line {
            text: "Before you try something"
            Field { id: what; hint: "Name, if you like"; implicitWidth: 200; onSent: { root.run("make", text || "By hand"); text = ""; } }
            Btn { enabled: !act.running; text: "Make a snapshot"; onClicked: what.sent() }
        }
    }
    Group {
        visible: root.all.length > 0
        title: "Go back to"
        Repeater {
            model: root.all
            Line {
                id: row
                required property var modelData
                text: root.name(modelData); sub: root.when(modelData)
                Btn { text: "Go back"; tip: "Go back to " + root.when(row.modelData); onClicked: Quickshell.execDetached(["kitty", "--hold", "--class", "tay-update", "bash", root.script, "back", String(row.modelData.n)]) }
            }
        }
    }
}
