import QtQuick
import QtQuick.Layouts

GridLayout {
    columns: 2; rowSpacing: 14; columnSpacing: 10
    Name { text: "Keyboard layout" } Pick { key: "kbLayout"; options: [["de", "German"], ["us", "English (US)"], ["gb", "English (UK)"], ["at", "Austrian"], ["ch", "Swiss"]] }
    Name { text: "Repeat starts after" } Num { key: "keyDelay"; from: 150; to: 1000; step: 50; unit: " ms" }
    Name { text: "Repeat speed" } Num { key: "keyRate"; from: 10; to: 80; step: 5; unit: " per s" }
    Name { text: "Num Lock at start" } Pick { key: "numlock"; options: [[true, "On"], [false, "Off"]] }
    Head { text: "Mouse" }
    Name { text: "Speed" } Num { key: "mouseSpeed"; from: -1; to: 1; step: 0.1 }
    Name { text: "Acceleration" } Pick { key: "mouseFlat"; options: [[false, "On"], [true, "Off, best for games"]] }
    Name { text: "Scrolling" } Pick { key: "scrollFlip"; options: [[false, "Normal"], [true, "Reversed"]] }
    Name { text: "Window in focus" } Pick { key: "focusFollows"; options: [[true, "Under the mouse"], [false, "Last clicked"]] }
    Head { text: "Shortcuts" }
    Name { text: "" } Btn { text: "Show all shortcuts"; onClicked: { Ui.page = ""; Ui.open = "keys"; } }
}
