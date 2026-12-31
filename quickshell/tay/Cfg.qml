pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Every look option. Saved to ~/.config/tay-shell/settings.json, which hyprland.lua also reads.
Singleton {
    id: root
    property alias s: opts
    // Colours. Light, dark or by the time of day; with a hint of the accent in the greys if wanted.
    SystemClock { id: day; precision: SystemClock.Hours }
    readonly property bool light: opts.theme === "light" || opts.theme === "day" && day.hours >= 7 && day.hours < 19
    readonly property color base: opts.accentFrom === "picture" && opts.wall === "image" && opts.wallImage ? (pictureAccent || opts.accent) : opts.accent
    property string pictureAccent: ""
    readonly property color accent: readable(base)
    readonly property color bg: strong ? (light ? "#ffffff" : "#000000") : tinted(light ? "#f3f2f5" : "#161618")
    readonly property bool strong: opts.contrast
    readonly property color raised: strong ? (light ? "#f2f2f2" : "#141414") : tinted(light ? "#fcfbfd" : "#1f1f22")
    readonly property color line: strong ? (light ? "#8a8a8a" : "#6e6e6e") : tinted(light ? "#dedde3" : "#2c2c30")
    readonly property color lift: strong ? (light ? "#b8b8b8" : "#555555") : tinted(light ? "#cfced6" : "#3a3a41")   // under the pointer, chosen part of a row
    readonly property color knob: tinted(light ? "#b9b8c2" : "#4a4a51")   // unlit dots
    readonly property color text: strong ? (light ? "#000000" : "#ffffff") : light ? "#1b1b1f" : "#f2f2f2"
    readonly property color dim: strong ? (light ? "#303030" : "#d8d8d8") : light ? "#5f5f69" : "#9a9aa2"
    function tinted(c) { c = Qt.color(c); return opts.tint ? Qt.hsla(base.hslHue < 0 ? 0 : base.hslHue, base.hslSaturation * (light ? 0.35 : 0.16), c.hslLightness, 1) : c; }
    function shine(c) { const f = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b); }
    function contrast(a, b) { const x = shine(a), y = shine(b); return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05); }
    // The same colour, darker on light or lighter on dark until words in it can be read.
    function readable(c) {
        const under = Qt.color(light ? "#f3f2f5" : "#161618");
        for (let i = 0; i < 30 && contrast(c, under) < (strong ? 7 : 4); i++) c = Qt.hsla(Math.max(0, c.hslHue), c.hslSaturation, c.hslLightness + (light ? -0.03 : 0.03), 1);
        return c;
    }
    // The picture's strongest colour.
    ColorQuantizer {
        source: opts.accentFrom === "picture" && opts.wall === "image" && opts.wallImage ? "file://" + opts.wallImage : ""
        depth: 4; rescaleSize: 96
        onColorsChanged: { const best = [...colors].sort((a, b) => root.vivid(b) - root.vivid(a))[0]; root.pictureAccent = best && root.vivid(best) > 0.05 ? String(best) : ""; }
    }
    function vivid(c) { return c.hslSaturation * (1 - Math.abs(2 * c.hslLightness - 1)); }
    readonly property string palette: JSON.stringify({ light: light, bg: String(bg), raised: String(raised), line: String(line), text: String(text), dim: String(dim), accent: String(accent) })
    onPaletteChanged: if (ready) apply.restart()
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
    readonly property var keyboards: [["de", "German"], ["us", "English (US)"], ["gb", "English (UK)"], ["at", "Austrian"], ["ch", "Swiss"], ["fr", "French"], ["be", "Belgian"], ["es", "Spanish"], ["it", "Italian"], ["pt", "Portuguese"], ["br", "Brazilian"], ["nl", "Dutch"],
        ["pl", "Polish"], ["cz", "Czech"], ["se", "Swedish"], ["no", "Norwegian"], ["dk", "Danish"], ["fi", "Finnish"], ["tr", "Turkish"], ["hu", "Hungarian"]]
    readonly property bool motion: opts.motion && !Game.on   // the one switch every animation follows
    readonly property int ms: motion ? 160 : 0
    // Windows and apps (GTK, browsers) follow it too.
    function still() { return `hyprctl eval 'hl.config({ animations = { enabled = ${motion} } })'; gsettings set org.gnome.desktop.interface enable-animations ${motion}`; }
    onMotionChanged: Quickshell.execDetached(["sh", "-c", still()])
    property bool ready: false   // true once the saved settings are in
    readonly property string home: Quickshell.env("HOME")

    function set(key, value) { opts[key] = value; }
    function reset() {
        const d = { accent: "#a978ff", theme: "dark", accentFrom: "mine", tint: false, rail: "left", bars: "{}", railSize: 56, railFloat: false, radius: 10, gap: 4, border: 2, motion: true,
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
        onLoadFailed: { opts.welcomed = false; writeAdapter(); root.ready = true; }
        JsonAdapter {
            id: opts
            property string accent: "#a978ff"
            property string theme: "dark"        // dark, light or day
            property string accentFrom: "mine"   // mine or picture
            property bool tint: false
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
            property int focusMinutes: 25
            property list<string> focusHide: ["discord", "com.discordapp.Discord", "vesktop", "org.telegram.desktop", "signal-desktop", "steam"]   // out of sight during focus
            property int textSize: 100      // per cent, in apps
            property int pointer: 24
            property bool contrast: false
            property string filter: "none"  // colours for colour-blind eyes: none, red, green, blue or grey
            property bool flash: false
            property bool reader: false
            property bool fps: false        // MangoHud in games
            property list<string> mutedApps: []
            property bool sounds: true
            property int soundVolume: 60
            property string soundPack: "wood"   // wood, glass, soft, pixel or own
            property string soundsOwn: "{}"     // own files by sound, as text
            property bool soundStart: true
            property bool soundNotes: true
            property bool soundKeys: true
            property bool soundPlug: true
            property string mainScreen: ""
            property bool welcomed: true   // false on a new PC: Welcome.qml asks the first questions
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
    Timer { id: apply; interval: 250; onTriggered: if (!Quickshell.env("TAY_LOCK")) Quickshell.execDetached(["sh", "-c", 'python3 "$0" "$1"; hyprctl reload; ' + root.still(), Quickshell.shellPath("theme.py"), root.palette]) }
}
