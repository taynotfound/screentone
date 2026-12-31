import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: root
    property var rows: []
    readonly property var names: ({ browser: "Web pages", pdf: "PDF", text: "Text and code", images: "Pictures", video: "Videos", music: "Music", archives: "Archives", files: "Folders", mail: "E-mail links", torrents: "Torrents" })
    spacing: 24
    Component.onCompleted: look.running = true
    Process { id: put; onExited: look.running = true }
    Process {
        id: look
        command: ["sh", Quickshell.shellPath("apps.sh")]
        stdout: StdioCollector { onStreamFinished: root.rows = text.trim().split("\n").map(l => { const [kind, now, apps] = l.split("\t"); return { kind: kind, now: now, apps: [...new Set([now, ...(apps ?? "").split(";")])].filter(a => a) }; }) }
    }
    Group {
        note: "Which app opens what when you double-click a file."
        Repeater {
            model: root.rows
            Line {
                id: row
                required property var modelData
                text: root.names[modelData.kind] ?? modelData.kind
                Drop { visible: row.modelData.apps.length > 0; value: row.modelData.now; options: row.modelData.apps.map(a => [a, Apps.entry(a.replace(/\.desktop$/, ""))?.name ?? a.replace(/\.desktop$/, "")])
                    onPicked: v => { put.command = ["sh", Quickshell.shellPath("apps.sh"), row.modelData.kind, v]; put.running = true; } }
                Label { visible: !row.modelData.apps.length; text: "No app installed"; color: Cfg.dim; font.pixelSize: 14 }
            }
        }
    }
}
