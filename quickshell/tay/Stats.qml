pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// How busy the PC is. Only looks while a widget on a visible desktop asks for it.
Singleton {
    id: root
    property int watchers: 0
    property int cpu: 0
    property int mem: 0
    property int gpu: -1
    property int temp: 0
    Process {
        running: root.watchers > 0
        command: ["bash", Quickshell.shellPath("stats.sh")]
        stdout: SplitParser { onRead: l => { [root.cpu, root.mem, root.gpu, root.temp] = l.split(" ").map(Number); } }
    }
}
