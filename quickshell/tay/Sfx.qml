pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Screentone's own sounds, made by sounds.py. Silent in quiet and game mode, except for what must be heard.
Singleton {
    id: root
    property var last: ({})
    property bool settled: false   // things that are there at login are not news
    readonly property var own: { try { return JSON.parse(Cfg.s.soundsOwn); } catch (e) { return {}; } }
    // Own sounds that are missing come from the wood pack.
    function file(name) { return Cfg.s.soundPack === "own" && own[name] ? own[name] : Quickshell.shellPath("sounds/" + (Cfg.s.soundPack === "own" ? "wood" : Cfg.s.soundPack) + "/" + name + ".wav"); }
    function setOwn(name, path) { const all = Object.assign({}, own); if (path) all[name] = path; else delete all[name]; Cfg.set("soundsOwn", JSON.stringify(all)); }
    function pack(name) { Cfg.set("soundPack", name); test("notify"); Quickshell.execDetached(["bash", Quickshell.shellPath("sound-theme.sh"), name === "own" ? "wood" : name]); }   // other apps too
    // group: the switch in Settings, Sound. must: also in quiet and game mode.
    function play(name, group, must) {
        const now = Date.now();
        if (!Cfg.s.sounds || (group && !Cfg.s[group]) || (!must && (Cfg.s.quiet || Game.on)) || now - (last[name] ?? 0) < (name === "volume" ? 70 : 400)) return;
        last[name] = now;
        test(name);
    }
    function test(name) { Quickshell.execDetached(["pw-play", "--volume", String(Cfg.s.soundVolume / 100), file(name)]); }
    // Goodbye first, then off. Never waits long, so a stuck speaker cannot stop a shutdown.
    function leave(cmd) {
        const say = Cfg.s.sounds && Cfg.s.soundStart && !Cfg.s.quiet;
        Quickshell.execDetached(["sh", "-c", (say ? 'timeout 2.5 pw-play --volume "$1" "$2"; ' : "") + cmd, "sh", String(Cfg.s.soundVolume / 100), file("goodbye")]);
    }
    function lock() { play("lock", "soundKeys"); Quickshell.execDetached(["bash", Quickshell.shellPath("lock.sh")]); }

    // True right after login. The file is the one hello() leaves.
    readonly property bool fresh: !seen.loaded
    FileView { id: seen; path: Quickshell.env("XDG_RUNTIME_DIR") + "/tay-hello-" + Quickshell.env("XDG_SESSION_ID") + "-" + Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE"); blockLoading: true; printErrors: false; watchChanges: false }
    // Once per login: a restarted shell stays silent. Tries again while the speakers wake up.
    function hello() {
        Quickshell.execDetached(["sh", "-c", 'f="$XDG_RUNTIME_DIR/tay-hello-$XDG_SESSION_ID-$HYPRLAND_INSTANCE_SIGNATURE"; [ -e "$f" ] && exit; : > "$f"; [ "$3" = yes ] || exit; for i in 1 2 3 4 5 6 7 8; do wpctl inspect @DEFAULT_AUDIO_SINK@ >/dev/null 2>&1 && break; sleep 0.5; done; sleep 0.3; exec pw-play --volume "$1" "$2"',
            "sh", String(Cfg.s.soundVolume / 100), file("startup"), Cfg.s.sounds && Cfg.s.soundStart && !Cfg.s.quiet ? "yes" : "no"]);
    }
    readonly property bool ready: Cfg.ready
    onReadyChanged: if (ready) hello()
    Component.onCompleted: if (ready) hello()
    Timer { running: true; interval: 6000; onTriggered: root.settled = true }

    Process {
        running: Cfg.ready && Cfg.s.sounds && Cfg.s.soundPlug
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=usb/usb_device"]
        stdout: SplitParser { onRead: l => { const m = l.match(/^UDEV\s.*\s(add|remove)\s/); if (m && root.settled) root.play(m[1] === "add" ? "plug" : "unplug", "soundPlug"); } }
    }
}
