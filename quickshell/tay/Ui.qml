pragma Singleton
import QtQuick
import Quickshell

// Which overlay is open, plus helpers for talking to Hyprland.
Singleton {
    property string open: ""
    property var at: null           // screen it opens on, the main one unless a bar was clicked
    property string start: ""       // what the launcher begins with
    property string page: ""        // page of the settings window, empty when closed
    property string lastPage: "screens"
    property bool guides: false     // alignment lines on the real screens
    onOpenChanged: if (!open) at = null
    onPageChanged: { if (page) { lastPage = page; open = ""; } else guides = false; }
    readonly property var mainScreen: Quickshell.screens.find(s => s.name === Cfg.s.mainScreen) ?? Quickshell.screens[0]
    function toggle(what, screen) {
        const to = screen ?? mainScreen;
        if (open === what && at === to) { open = ""; return; }
        at = to; open = what;
        if (open === "panel") { Notes.unread = 0; Notes.popups = []; }
    }
    function hypr(lua) { Quickshell.execDetached(["hyprctl", "dispatch", lua]); }
    function tool(what) { open = ""; Quickshell.execDetached(["sh", "-c", 'sleep 0.2; exec bash "$1" "$2"', "sh", Quickshell.shellPath("tools.sh"), what]); }   // waits until the menu is gone
    function sh(cmd) { Quickshell.execDetached(["sh", "-c", cmd]); }
}
