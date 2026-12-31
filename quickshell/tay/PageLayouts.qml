import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    spacing: 24
    property string sure: ""   // layout whose Delete was clicked once
    Timer { running: !!root.sure; interval: 4000; onTriggered: root.sure = "" }
    Group {
        title: "Save what is open now"
        note: "Remembers which apps are open and where. Opening a layout starts what is missing and puts everything back in its place."
        Line {
            text: "Name"
            Field { id: name; hint: "Stream"; onSent: save.go() }
            Btn { id: save; text: Layouts.list.some(l => l.name === name.text.trim()) ? "Replace" : "Save"; strong: true; enabled: !!name.text.trim()
                function go() { if (enabled) { Layouts.run("save", name.text.trim()); name.text = ""; } }
                onClicked: go() }
        }
    }
    Group {
        visible: Layouts.list.length > 0
        title: "Your layouts"
        Repeater {
            model: Layouts.list
            Line {
                id: row
                required property var modelData
                required property int index
                text: modelData.name
                sub: (index < 9 ? "Super+Ctrl+" + (index + 1) + "   " : "") + modelData.apps.map(a => Apps.entry(a)?.name ?? a).join(", ")
                Btn { text: root.sure === row.modelData.name ? "Really delete" : "Delete"; onClicked: { if (root.sure === row.modelData.name) Layouts.run("drop", row.modelData.name); else root.sure = row.modelData.name; } }
                Btn { text: "Open"; onClicked: Layouts.open(row.modelData.name) }
            }
        }
        Line {
            text: "Open one when you log in"
            Drop { value: Cfg.s.layoutStart; options: [["", "None"], ...Layouts.list.map(l => [l.name, l.name])]; onPicked: v => Cfg.set("layoutStart", v) }
        }
    }
}
