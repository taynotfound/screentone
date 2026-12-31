pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Every look option. Saved to ~/.config/tay-shell/settings.json, which hyprland.lua also reads.
Singleton {
    id: root
    property alias s: opts
    readonly property color bg: "#161618"
    readonly property color raised: "#1f1f22"
    readonly property color line: "#2c2c30"
    readonly property color text: "#f2f2f2"
    readonly property color dim: "#9a9aa2"
    readonly property color accent: opts.accent
    // The bar of one screen: its side ("off" hides it) and what is on it, in order.
    readonly property var barsNow: { try { return JSON.parse(opts.bars); } catch (e) { return {}; } }
    readonly property var barFull: ["start", "spaces", "apps", "gap", "tray", "live", "claude", "volume", "clock"]
    readonly property var barShort: ["start", "spaces", "apps", "gap", "live", "volume", "clock"]
    function bar(name) { const b = barsNow[name] ?? {}; return { side: b.side ?? opts.rail, items: b.items ?? (name === Ui.mainScreen?.name ? barFull : barShort) }; }
    function setBar(name, change) { const all = JSON.parse(JSON.stringify(barsNow)); all[name] = Object.assign(all[name] ?? {}, change); opts.bars = JSON.stringify(all); }
    // A widget on the desktop: { screen, x, y } with x and y from 0 to 1, or nothing while it is off.
    readonly property var widgetsNow: { try { return JSON.parse(opts.widgets); } catch (e) { return {}; } }
    function widget(kind) { return widgetsNow[kind] ?? null; }
    function setWidget(kind, spot) { const all = JSON.parse(JSON.stringify(widgetsNow)); if (spot) all[kind] = spot; else delete all[kind]; opts.widgets = JSON.stringify(all); }
    readonly property bool motion: opts.motion && !Game.on   // the one switch every animation follows
    readonly property int ms: motion ? 160 : 0
    // Windows and apps (GTK, browsers) follow it too.
    function still() { return `hyprctl eval 'hl.config({ animations = { enabled = ${motion} } })'; gsettings set org.gnome.desktop.interface enable-animations ${motion}`; }
    onMotionChanged: Quickshell.execDetached(["sh", "-c", still()])
    property bool ready: false   // true once the saved settings are in
    readonly property string home: Quickshell.env("HOME")

    function set(key, value) { opts[key] = value; }
    function reset() {
        const d = { accent: "#a978ff", rail: "left", bars: "{}", railSize: 56, railFloat: false, radius: 10, gap: 4, border: 2, motion: true,
            clock: "dots", clockPlace: "bottom-left", clockSize: 9, clockDate: true, wall: "hills", wallImage: "", wallDots: 100, wallMotion: "calm",
            claudeAsk: "once", claudeSpeak: "voice", claudeFollow: true, claudeModel: "sonnet", claudeVoice: 0, claudeSpeed: 110 };
        for (const k in d) opts[k] = d[k];
    }

    FileView {
        path: root.home + "/.config/tay-shell/settings.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: { root.ready = true; apply.restart(); }
        onAdapterUpdated: { writeAdapter(); apply.restart(); }
        onLoadFailed: { writeAdapter(); root.ready = true; }
        JsonAdapter {
            id: opts
            property string accent: "#a978ff"
            property string rail: "left"
            property int railSize: 56
            property string bars: "{}"      // per screen, as text: Cfg.bar() reads it
            property bool menusHere: true   // menus opened with keys come up on the screen in use
            property bool railFloat: false
            property int radius: 10
            property int gap: 4
            property int border: 2
            property bool motion: true
            property string clock: "dots"
            property string clockPlace: "bottom-left"
            property int clockSize: 9
            property bool clockDate: true
            property string wall: "hills"
            property string wallImage: ""
            property int wallDots: 100
            property string wallMotion: "calm"
            property bool night: false   // only its own switch may turn this on
            property int nightTemp: 1000
            property bool snipSave: false   // copied screenshots are saved as files too
            property bool quiet: false
            property list<string> mutedApps: []
            property bool sounds: true
            property int soundVolume: 60
            property bool soundStart: true
            property bool soundNotes: true
            property bool soundKeys: true
            property bool soundPlug: true
            property string mainScreen: ""
            property string kbLayout: "de"
            property int keyDelay: 600
            property int keyRate: 25
            property bool numlock: false
            property real mouseSpeed: 0
            property bool mouseFlat: false
            property bool scrollFlip: false
            property bool focusFollows: true
            property string claudeAsk: "once"
            property string claudeSpeak: "voice"
            property bool claudeFollow: true
            property string claudeModel: "sonnet"
            property int claudeVoice: 0
            property int claudeSpeed: 110
            property string widgets: "{}"   // where each desktop widget is, as text: Cfg.widget() reads it
            property string weatherPlace: ""
            property bool weatherF: false
            property string layoutStart: ""   // layout opened at login
            property list<string> pinned: ["org.kde.dolphin", "firefox", "discord", "claude-desktop", "kitty"]
        }
    }
    // Window borders, gaps and corners live in Hyprland, so it rereads its config after a change. That would end game mode's stillness, so set it again.
    Timer { id: apply; interval: 250; onTriggered: Quickshell.execDetached(["sh", "-c", "hyprctl reload; " + root.still()]) }
}
