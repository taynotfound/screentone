//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    Variants { model: Quickshell.screens; Wall { required property var modelData; screen: modelData } }
    Variants { model: Quickshell.screens.filter(s => s.name !== "Virtual-Echo"); Rail { required property var modelData; screen: modelData } }
    Launcher {}
    Panel {}
    Clipboard {}
    Settings {}
    Variants { model: Quickshell.screens; Guides { required property var modelData; screen: modelData } }
    Shortcuts {}
    Popups {}
    Osd {}
    NightLight {}
    ClaudeBar {}
    Variants { model: Quickshell.screens; ClaudeMarks { required property var modelData; screen: modelData } }
    IpcHandler {
        target: "ui"
        function launcher(): void { Ui.toggle("launcher"); }
        function panel(): void { Ui.toggle("panel"); }
        function look(): void { Ui.page = "look"; }
        function settings(): void { Ui.page = Ui.page ? "" : Ui.lastPage; }
        function page(name: string): void { Ui.page = name; }
        function clipboard(): void { Ui.toggle("clipboard"); }
        function keys(): void { Ui.toggle("keys"); }
        function close(): void { Ui.open = ""; }
        function brighter(): void { Screens.step(0.1); }
        function darker(): void { Screens.step(-0.1); }
        function talk(): void { Ui.open = ""; Claude.talk(); }
        function type(): void { Ui.open = ""; Claude.type(); }
    }
}
