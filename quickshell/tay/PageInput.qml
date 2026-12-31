import QtQuick
import QtQuick.Layouts

ColumnLayout {
    spacing: 24
    Group {
        title: "Keyboard"
        Line { text: "Layout"; Drop { key: "kbLayout"; options: [["de", "German"], ["us", "English (US)"], ["gb", "English (UK)"], ["at", "Austrian"], ["ch", "Swiss"]] } }
        Line { text: "Repeat starts after"; Num { key: "keyDelay"; from: 150; to: 1000; step: 50; unit: " ms" } }
        Line { text: "Repeat speed"; Num { key: "keyRate"; from: 10; to: 80; step: 5; unit: "/s" } }
        Line { text: "Num Lock on at start"; Switch { key: "numlock" } }
        Line { text: "Shortcuts"; Btn { text: "Show all"; onClicked: { Ui.page = ""; Ui.toggle("keys"); } } }
    }
    Group {
        title: "Mouse"
        Line { text: "Speed"; Num { key: "mouseSpeed"; from: -1; to: 1; step: 0.1 } }
        Line { text: "Acceleration"; sub: "Off is best for games"; Switch { key: "mouseFlat"; flip: true } }
        Line { text: "Scroll the other way"; Switch { key: "scrollFlip" } }
        Line { text: "Window under the mouse gets the keys"; sub: "Off: the one you clicked last"; Switch { key: "focusFollows" } }
    }
}
