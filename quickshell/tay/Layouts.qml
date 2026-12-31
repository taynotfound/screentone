pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Saved layouts: which apps are open and where. layouts.py does the work.
Singleton {
    id: root
    property var list: []   // { name, apps }, in the order of their keys
    readonly property string file: Cfg.home + "/.config/tay-shell/layouts.json"
    readonly property string script: Quickshell.shellPath("layouts.py")
    function run(...args) { Quickshell.execDetached(["python3", script, ...args]); }
    function open(name) { run("open", name); }
    FileView {
        path: root.file; watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: { try { root.list = Object.entries(JSON.parse(text())).map(([n, es]) => ({ name: n, apps: es.map(e => e.app) })); } catch (e) { root.list = []; } }
    }
    // Once per login, not each time the shell restarts.
    Process {
        running: Cfg.ready && !!Cfg.s.layoutStart
        command: ["sh", "-c", 'f="$XDG_RUNTIME_DIR/tay-layout-$HYPRLAND_INSTANCE_SIGNATURE"; [ -e "$f" ] && exit; : > "$f"; [ "$(ps -o etimes= -C Hyprland | sort -n | head -1)" -lt 90 ] && exec python3 "$0" open "$1"', root.script, Cfg.s.layoutStart]
    }
}
