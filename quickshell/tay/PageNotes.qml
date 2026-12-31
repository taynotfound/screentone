import QtQuick
import QtQuick.Layouts
import Quickshell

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
        title: "Focus"
        note: "Nothing pops up and these apps go out of sight. At the end they come back, and a message says what waited. Start it in the quick panel."
        Line { text: "How long"; Pick { key: "focusMinutes"; options: [[15, "15"], [25, "25"], [50, "50"], [90, "90"]] } Label { text: "minutes"; color: Cfg.dim; font.pixelSize: 14 } }
        Repeater {
            model: [...new Set(Cfg.s.focusHide.map(i => Apps.entry(i)?.id).filter(i => i))]
            Line { id: hid; required property string modelData; text: "Hide " + Notes.name(modelData)
                Btn { text: "Keep it"; onClicked: Cfg.set("focusHide", Cfg.s.focusHide.filter(i => i !== hid.modelData && Apps.entry(i)?.id !== hid.modelData)) } }
        }
        Line { text: "Hide another"; Drop { value: ""; options: [["", "Choose an app"], ...DesktopEntries.applications.values.filter(e => !e.noDisplay).map(e => [e.id, e.name]).sort((a, b) => a[1].localeCompare(b[1]))]; onPicked: v => { if (v) Cfg.set("focusHide", [...Cfg.s.focusHide, v]); } } }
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
