import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    spacing: 24
    // Apps with something in the list now, and the muted ones.
    readonly property var apps: [...new Set([...Cfg.s.mutedApps, ...Notes.groups.map(g => g.key)])].sort((a, b) => Notes.name(a).localeCompare(Notes.name(b)))
    Group {
        Line { text: "Quiet"; sub: "Nothing pops up. Everything still waits in the quick panel."; Switch { key: "quiet" } }
        Line { text: "Sound"; Switch { key: "soundNotes" } }
    }
    Group {
        title: "Apps"
        note: "An app that is off makes no sound and never pops up. Apps show up here after their first notification; the bell in the quick panel does the same."
        Repeater {
            model: root.apps
            Line { id: row; required property string modelData; text: Notes.name(modelData)
                Switch { on: !Notes.muted(row.modelData); onToggled: Notes.mute(row.modelData, !Notes.muted(row.modelData)) } }
        }
        Line { visible: !root.apps.length; text: "No notifications yet" }
    }
}
