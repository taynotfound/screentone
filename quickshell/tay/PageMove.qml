import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Apps, settings and look in one file, for the next PC or after a new installation.
ColumnLayout {
    id: root
    readonly property string script: Quickshell.shellPath("move.py")
    property var saved: null
    property string later: ""   // the installer brought a file, its apps are not here yet
    spacing: 24
    function open(what, file) { Quickshell.execDetached(["kitty", "--hold", "--class", "tay-update", "python3", script, what, file]); }
    Process { running: true; command: ["python3", root.script, "later"]; stdout: StdioCollector { onStreamFinished: root.later = text.trim() } }
    Process {
        id: save
        command: ["sh", "-c", 'f=$(zenity --file-selection --save --title="Save my desktop" --filename="$HOME/my-desktop.screentone") || exit 0; case $f in *.screentone) ;; *) f=$f.screentone;; esac; python3 "$0" save "$f"', root.script]
        onStarted: root.saved = null
        stdout: StdioCollector { onStreamFinished: { if (text) try { root.saved = JSON.parse(text); } catch (e) { root.saved = { error: "It could not be saved." }; } } }
    }
    Process {
        id: load
        command: ["zenity", "--file-selection", "--title=Open a saved desktop", "--file-filter=Saved desktops | *.screentone"]
        stdout: StdioCollector { onStreamFinished: if (text.trim()) root.open("load", text.trim()) }
    }
    Group {
        visible: !!root.later
        Line { text: "Your apps are waiting"; sub: "From the file the installer found"; Btn { strong: true; text: "Install them"; onClicked: root.open("apps", root.later) } }
    }
    Group {
        title: "Take it with you"
        note: "In it: the list of your apps, all settings here, your picture, fonts and sounds, and what you changed in the terminal and editor. Not in it: documents, browser data, passwords and logins."
        Line {
            text: "This desktop in one file"
            sub: !root.saved ? "Keep it on a stick, or anywhere but this PC" : root.saved.error ?? "Saved " + root.saved.apps + " apps and your settings to " + root.saved.file.replace(Cfg.home, "~")
            Btn { strong: true; enabled: !save.running; text: "Save"; onClicked: save.running = true }
        }
        Line { visible: (root.saved?.left?.length ?? 0) > 0; text: "Left out, too big or with a password in it"; sub: (root.saved?.left ?? []).join(", ") }
    }
    Group {
        title: "Bring it here"
        note: "Only open a file you saved yourself. What it replaces is kept next to it, ending in .before-tay. The Screentone installer finds the file by itself if it is on a plugged-in stick."
        Line { text: "From a saved file"; sub: "Settings at once, then it asks about the apps"; Btn { enabled: !load.running; text: "Open"; onClicked: load.running = true } }
    }
}
