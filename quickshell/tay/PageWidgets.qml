import QtQuick
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    id: root
    spacing: 24
    readonly property var kinds: [["music", "Music", "Cover, title and buttons"], ["weather", "Weather", "Now and the next days"], ["timers", "Timers", "Start one with a click"], ["stats", "This PC", "Processor, memory and graphics"]]
    Group {
        title: "On the desktop"
        note: "Drag a widget to where you want it, also to another screen. You see them when no window is in the way."
        Repeater {
            model: root.kinds
            Line { id: row; required property var modelData; required property int index
                text: modelData[1]; sub: modelData[2]
                Switch { tip: row.modelData[1]; on: !!Cfg.widget(row.modelData[0]); onToggled: v => Cfg.setWidget(row.modelData[0], v ? { screen: Ui.mainScreen.name, x: 1, y: row.index / 3 } : null) } }
        }
    }
    Group {
        title: "Weather"
        note: "Comes from open-meteo.com, which only gets the rough position of the place you pick. Leave it empty and nothing is asked."
        Line {
            text: "Place"; sub: Weather.note || (Weather.place ? Weather.place.name : "Not set")
            Btn { visible: !!Weather.place; text: "Remove"; onClicked: Weather.choose(null) }
            Field { id: town; hint: "Town"; onSent: Weather.search(text) }
            Btn { text: "Search"; enabled: !!town.text.trim(); onClicked: Weather.search(town.text) }
        }
        Repeater {
            model: Weather.found
            Line { id: hit; required property var modelData; text: modelData.name; sub: modelData.more; Btn { text: "Use"; strong: true; onClicked: { Weather.choose(hit.modelData); town.text = ""; } } }
        }
        Line { text: "Degrees"; Pick { value: Cfg.s.weatherF; options: [[false, "Celsius"], [true, "Fahrenheit"]]; onPicked: v => Cfg.set("weatherF", v) } }
    }
}
