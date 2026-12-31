import QtQuick
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    spacing: 24
    Component.onCompleted: Dictate.look()
    Group {
        title: "Keyboard"
        Line { text: "Layout"; Drop { key: "kbLayout"; options: Cfg.keyboards } }
        Line { text: "Repeat starts after"; Num { key: "keyDelay"; from: 150; to: 1000; step: 50; unit: " ms" } }
        Line { text: "Repeat speed"; Num { key: "keyRate"; from: 10; to: 80; step: 5; unit: "/s" } }
        Line { text: "Num Lock on at start"; Switch { key: "numlock" } }
        Line { text: "Shortcuts"; Btn { text: "Show all"; onClicked: { Ui.page = ""; Ui.toggle("keys"); } } }
    }
    Group {
        title: "Dictation"
        note: "It types into the window you are in. All of it happens on this PC, nothing is sent anywhere. It understands 25 European languages."
        Line { visible: Dictate.there; text: "Hold Super and D, and speak"; sub: "Or tap it: then a pause ends it" }
        Line { visible: !Dictate.there; text: "Its speech model is missing"; sub: "620 MB, with Claude's voice"; Btn { strong: true; text: "Download"; onClicked: { Quickshell.execDetached(["kitty", "--hold", "bash", Dictate.dir + "/app/get-models.sh"]); again.running = true; } } }
        Timer { id: again; interval: 5000; repeat: true; running: false; onTriggered: { Dictate.look(); if (Dictate.there) running = false; } }
    }
    Group {
        title: "Mouse"
        Line { text: "Speed"; Num { key: "mouseSpeed"; from: -1; to: 1; step: 0.1 } }
        Line { text: "Acceleration"; sub: "Off is best for games"; Switch { key: "mouseFlat"; flip: true } }
        Line { text: "Scroll the other way"; Switch { key: "scrollFlip" } }
        Line { text: "Window under the mouse gets the keys"; sub: "Off: the one you clicked last"; Switch { key: "focusFollows" } }
    }
}
