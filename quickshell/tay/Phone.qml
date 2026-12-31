pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The paired phone, through KDE Connect. Gone from the panel while it is out of reach.
Singleton {
    id: root
    property var info: ({})   // { id, name, charge, charging }
    readonly property bool there: !!info.id
    readonly property bool watched: Ui.open === "panel"
    onWatchedChanged: if (watched) look.running = true
    Timer { running: root.watched; repeat: true; interval: 10000; onTriggered: look.running = true }
    Process {
        id: look
        command: ["bash", Quickshell.shellPath("phone.sh"), "look"]
        stdout: StdioCollector { onStreamFinished: { try { root.info = JSON.parse(text); } catch (e) { root.info = {}; } } }
    }
    function run(what) { Quickshell.execDetached(["bash", Quickshell.shellPath("phone.sh"), what, info.id, info.name]); }
}
