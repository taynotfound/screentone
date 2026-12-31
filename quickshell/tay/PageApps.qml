import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

GridLayout {
    id: root
    property var rows: []
    readonly property var names: ({ browser: "Web pages", pdf: "PDF", text: "Text and code", images: "Pictures", video: "Videos", music: "Music", archives: "Archives", files: "Folders", mail: "E-mail links", torrents: "Torrents" })
    columns: 2; rowSpacing: 14; columnSpacing: 10
    Component.onCompleted: look.running = true
    Process { id: put; onExited: look.running = true }
    Process {
        id: look
        command: ["sh", Quickshell.shellPath("apps.sh")]
        stdout: StdioCollector { onStreamFinished: root.rows = text.trim().split("\n").map(l => { const [kind, now, apps] = l.split("\t"); return { kind: kind, now: now, apps: [...new Set([now, ...(apps ?? "").split(";")])].filter(a => a) }; }) }
    }
    Hint { text: "Which app opens what when you double-click a file." }
    Repeater {
        model: root.rows
        RowLayout {
            id: row
            required property var modelData
            Layout.columnSpan: 2; spacing: 10
            Name { text: root.names[row.modelData.kind] ?? row.modelData.kind }
            Pick { visible: row.modelData.apps.length > 0; value: row.modelData.now; options: row.modelData.apps.map(a => [a, Apps.entry(a.replace(/\.desktop$/, ""))?.name ?? a.replace(/\.desktop$/, "")])
                onPicked: v => { put.command = ["sh", Quickshell.shellPath("apps.sh"), row.modelData.kind, v]; put.running = true; } }
            Label { visible: !row.modelData.apps.length; topPadding: 7; text: "No app installed for this"; color: Cfg.dim }
        }
    }
}
