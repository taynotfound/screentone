pragma Singleton
import QtQuick
import Quickshell

// Maps apps to tay's own icons. Anything else keeps its normal icon.
Singleton {
    readonly property var icons: ({
        "tay-install": "install", "tay-drop": "terminal", firefox: "firefox", discord: "discord", nvim: "code", dolphin: "files", nautilus: "files", claude: "claude", kitty: "terminal", konsole: "terminal", alacritty: "terminal",
        telegram: "telegram", signal: "signal", steam: "steam", heroic: "steam", obs: "obs", stremio: "video", vlc: "video", haruna: "video", spotify: "spotify",
        "ente.auth": "shield", bitwarden: "shield", proton: "shield", termius: "server", rustdesk: "remote", code: "code", systemsettings: "settings", quickshell: "settings", "tay-settings": "settings", btop: "monitor-graph",
        systemmonitor: "monitor-graph", mixxx: "music", audacity: "music", element: "chat", scrcpy: "camera"
    })
    function icon(id) {
        const k = (id ?? "").toLowerCase();
        for (const n in icons) if (k.includes(n)) return icons[n];
        return "";
    }
    // Starts an app or a command. Game launchers get the FPS display along, if it is on.
    function start(what) {
        const cmd = what.command ?? what;
        if (Cfg.s.fps && /steam|heroic|lutris|bottles|faugus/i.test(what.id ?? cmd[0])) Quickshell.execDetached({ command: [...cmd], environment: { MANGOHUD: "1" } });
        else if (what.execute) what.execute();
        else Quickshell.execDetached([...cmd]);
    }
    function entry(id) { DesktopEntries.applications.values.length;   // names load after the shell starts, so look again then
        if (id === "org.quickshell") id = "tay-settings";   // the settings window
        if (id === "claude-desktop" && !DesktopEntries.byId(id)) id = "com.anthropic.Claude";   // its new name
        return DesktopEntries.byId(id) ?? DesktopEntries.heuristicLookup(id); }
}
