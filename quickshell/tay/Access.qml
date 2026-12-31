import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// What Settings, Easier to use changes outside the shell. Colour filters and the pointer in new apps are in hyprland.lua.
Scope {
    id: root
    readonly property string sizes: Cfg.ready ? Cfg.s.textSize + " " + Cfg.s.pointer : ""
    property string done: "100 24"   // the defaults need no command at login
    onSizesChanged: {
        if (!sizes || sizes === done) return;
        done = sizes;
        const text = Cfg.s.textSize / 100, pt = Math.round(11 * text);
        Quickshell.execDetached(["sh", "-c", 'i=org.gnome.desktop.interface; gsettings set $i text-scaling-factor "$1"; gsettings set $i cursor-size "$2"; t=$(gsettings get $i cursor-theme | tr -d "\'"); hyprctl setcursor "${t:-default}" "$2"; ' +
            'f="${XDG_CONFIG_HOME:-$HOME/.config}/kdeglobals"; [ -f "$f" ] && sed -i -E "s/^((font|menuFont|toolBarFont|smallestReadableFont)=[^,]*),[0-9.]+/\\1,$3/" "$f"', "sh", text.toFixed(2), String(Cfg.s.pointer), String(pt)]);
    }
    // Reads the screen aloud.
    readonly property bool reads: Cfg.ready && Cfg.s.reader
    onReadsChanged: Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "toolkit-accessibility", String(reads)])
    Process { running: root.reads; command: ["orca", "--replace"] }
    // A frame around every screen instead of, or next to, the notification sound.
    property bool lit: false
    Connections { target: Notes; function onArrived() { if (Cfg.s.flash) { root.lit = true; dark.restart(); } } }
    Timer { id: dark; interval: 700; onTriggered: root.lit = false }
    Variants {
        model: root.lit ? Quickshell.screens : []
        PanelWindow {
            required property var modelData
            screen: modelData
            WlrLayershell.layer: WlrLayer.Overlay; WlrLayershell.namespace: "tay-flash"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"; mask: Region {}
            Rectangle { anchors.fill: parent; color: "transparent"; border.width: 14; border.color: Cfg.accent }
        }
    }
    // The FPS display of games, MangoHud. Its file is only ours when it says so; in your own one just its on and off changes.
    readonly property bool fps: Cfg.ready && Cfg.s.fps
    property bool fpsSet: false
    onFpsChanged: if (Cfg.ready && (fps || fpsSet)) { fpsSet = true; Quickshell.execDetached(["bash", Quickshell.shellPath("fps.sh"), fps ? "on" : "off"]); }
}
