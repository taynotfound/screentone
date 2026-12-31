pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Game mode: no animations, no pop-ups, still wallpaper, full processor speed. On by itself while a game fills a screen.
Singleton {
    id: root
    property bool manual: false
    readonly property bool playing: ToplevelManager.toplevels.values.some(t => t.fullscreen && /^(steam_app_|gamescope)|\.exe$/i.test(t.appId ?? ""))
    readonly property bool on: manual || playing
    onOnChanged: Quickshell.execDetached(on ? ["hyprctl", "eval", "hl.config({ animations = { enabled = false } })"] : ["hyprctl", "reload"])
    Process { running: root.on; command: ["sh", "-c", "command -v gamemoded >/dev/null && exec gamemoded -r; exec sleep infinity"] }
}
