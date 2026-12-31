import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: root
    property bool orca: false
    spacing: 24
    Process { id: look; running: true; command: ["sh", "-c", "command -v orca"]; onExited: code => root.orca = code === 0 }
    Timer { running: !root.orca; interval: 3000; repeat: true; onTriggered: look.running = true }
    Group {
        title: "Seeing"
        Line { text: "Text in apps"; sub: "Open apps may need a restart"; Pick { key: "textSize"; options: [[100, "Normal"], [115, "Bigger"], [130, "Big"], [150, "Huge"]] } }
        Line { text: "Everything bigger"; sub: "The scale of each screen"; Btn { text: "Screens"; onClicked: Ui.page = "screens" } }
        Line { text: "Pointer"; Pick { key: "pointer"; options: [[24, "Normal"], [36, "Bigger"], [48, "Big"], [72, "Huge"]] } }
        Line { text: "Strong contrast"; sub: "Black or white behind the text, clear lines"; Switch { key: "contrast" } }
        Line { text: "Magnifier"; sub: "Super, Ctrl and the mouse wheel" }
    }
    Group {
        title: "Colours"
        note: "Colours that are hard to tell apart get shifted to ones that are not. Everything on the screen changes, pictures and games too."
        Line { text: "Hard to tell apart"; Drop { key: "filter"; options: [["none", "Nothing"], ["red", "Red (protanopia)"], ["green", "Green (deuteranopia)"], ["blue", "Blue (tritanopia)"], ["grey", "All: show greys"]] } }
    }
    Group {
        title: "Hearing"
        Line { text: "Flash the screen"; sub: "A frame lights up when something new comes in"; Switch { key: "flash" } }
    }
    Group {
        title: "Reading aloud"
        note: "Orca reads what is selected in Firefox and most apps. This desktop's own menus only tell it their names."
        Line {
            text: "Screen reader"; sub: root.orca ? "" : "Orca is not installed"
            Btn { visible: !root.orca; text: "Install"; onClicked: Quickshell.execDetached(["kitty", "--hold", "sudo", "pacman", "-S", "--needed", "orca", "speech-dispatcher", "espeak-ng"]) }
            Switch { visible: root.orca; key: "reader" }
        }
    }
    Group {
        title: "Less to do by hand"
        Line { text: "Animations"; Switch { key: "motion" } }
        Line { text: "Dictation"; sub: "Hold Super and D, and speak"; Btn { text: "Set up"; onClicked: Ui.page = "input" } }
        Line { text: "Claude"; sub: "Can use the PC for you, by voice"; Btn { text: "Set up"; onClicked: Ui.page = "claude" } }
    }
}
