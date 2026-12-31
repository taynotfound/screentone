pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.UPower

// Game mode: no animations, no pop-ups, still wallpaper, full processor speed. On by itself while a game fills a screen.
Singleton {
    id: root
    property bool manual: false
    readonly property bool playing: ToplevelManager.toplevels.values.some(t => t.fullscreen && /^(steam_app_|gamescope)|\.exe$/i.test(t.appId ?? ""))
    readonly property bool on: manual || playing
    property var before: PowerProfile.Balanced   // power profile to go back to
    onOnChanged: {
        Quickshell.execDetached(on ? ["hyprctl", "eval", "hl.config({ animations = { enabled = false } })"] : ["hyprctl", "reload"]);
        if (on) before = PowerProfiles.profile;
        if (!on) PowerProfiles.profile = before;
        else if (PowerProfiles.hasPerformanceProfile) PowerProfiles.profile = PowerProfile.Performance;
    }
}
