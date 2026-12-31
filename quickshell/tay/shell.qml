//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    readonly property var layouts: Layouts   // and for the layout opened at login
    readonly property var sounds: Sfx   // loaded right away, for the login sound
    Variants { model: Quickshell.screens; Wall { required property var modelData; screen: modelData } }
    Variants { model: Quickshell.screens.filter(s => s.name !== "Virtual-Echo"); Rail { required property var modelData; screen: modelData } }
    Launcher {}
    Panel {}
    Clipboard {}
    Games {}
    Calendar {}
    Switcher {}
    Overview { id: over }
    Settings {}
    Welcome {}
    Variants { model: Quickshell.screens; Guides { required property var modelData; screen: modelData } }
    Shortcuts {}
    Popups {}
    Osd {}
    NightLight {}
    Access {}
    // The installer brought the apps of the old PC along: ask about them at the first login
    Process {
        running: true; command: ["python3", Quickshell.shellPath("move.py"), "waiting"]
        stdout: StdioCollector { onStreamFinished: if (text.trim()) Quickshell.execDetached(["kitty", "--hold", "--class", "tay-update", "python3", Quickshell.shellPath("move.py"), "apps", text.trim()]) }
    }
    readonly property bool focusing: Focus.on   // starts Focus with the shell
    DictateBar {}
    ClaudeBar {}
    Variants { model: Quickshell.screens; ClaudeMarks { required property var modelData; screen: modelData } }
    Variants { model: Quickshell.screens; SnipScreen { required property var modelData; screen: modelData } }
    Variants { model: Snip.pins; Pin {} }
    IpcHandler {
        target: "ui"
        function launcher(): void { Ui.toggle("launcher"); }
        function panel(): void { Ui.toggle("panel"); }
        function look(): void { Ui.page = "look"; }
        function settings(): void { Ui.page = Ui.page ? "" : Ui.lastPage; }
        function page(name: string): void { Ui.page = name; }
        function overview(): void { if (Ui.open === "overview") over.next(1); else Ui.toggle("overview"); }
        function snip(): void { Snip.start(); }
        function record(): void { Rec.toggle(); }
        function tool(name: string): void { Ui.tool(name); }
        function lock(): void { Sfx.lock(); }
        function sound(name: string): void { Sfx.play(name); }
        function game(): void { Game.manual = !Game.manual; }
        function layout(which: string): void { Layouts.open(which); }
        function emoji(): void { Ui.start = ":"; Ui.open = ""; Ui.toggle("launcher"); }
        function games(): void { Ui.toggle("games"); }
        function focus(): void { Focus.toggle(); }
        function dictate(key: string): void { key === "down" ? Dictate.down() : Dictate.up(); }
        function clipboard(): void { Ui.toggle("clipboard"); }
        function calendar(): void { Ui.toggle("calendar"); }
        function keys(): void { Ui.toggle("keys"); }
        function close(): void { Ui.open = ""; }
        function brighter(): void { Screens.step(0.1); }
        function darker(): void { Screens.step(-0.1); }
        function talk(): void { Ui.open = ""; Claude.talk(); }
        function type(): void { Ui.open = ""; Claude.type(); }
    }
}
