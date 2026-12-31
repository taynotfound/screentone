import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

ColumnLayout {
    id: root
    property var facts: []
    property string backup: ""
    spacing: 24
    Process {
        running: true
        command: ["sh", "-c", ". /etc/os-release; echo \"Flavour|Screentone, unofficial\"; echo \"System|$PRETTY_NAME, Linux $(uname -r)\"; echo \"Computer name|$(uname -n)\"; echo \"Processor|$(sed -n 's/^model name.*: //p' /proc/cpuinfo | head -1)\"; g=$(nvidia-smi --query-gpu=name,driver_version --format=csv,noheader 2>/dev/null | sed 's/, /, driver /'); [ -n \"$g\" ] && echo \"Graphics|$g\"; echo \"Memory|$(awk '/MemTotal/{printf \"%.0f GB\", $2/1048576}' /proc/meminfo)\"; df -B GB --output=target,avail,size -x tmpfs -x devtmpfs -x efivarfs 2>/dev/null | awk 'function n(x){x+=0; return x<1000 ? x\" GB\" : sprintf(\"%.1f TB\", x/1000)} $1==\"/\"{print \"System disk|\"n($2)\" free of \"n($3)} $1~/^\\/run\\/media/{print \"Drive|\"n($2)\" free of \"n($3)}'; echo \"Running for|$(uptime -p | sed 's/^up //')\""]
        stdout: StdioCollector { onStreamFinished: root.facts = text.trim().split("\n").map(l => l.split("|")) }
    }
    Process {
        running: true
        command: ["sh", "-c", "systemctl --user cat home-backup.service >/dev/null 2>&1 || exit 0; s=$(systemctl --user show home-backup.service -p ActiveState --value); r=$(systemctl --user show home-backup.service -p Result --value); l=$(ls -d /run/media/\"$USER\"/*/home-backups/20*_* 2>/dev/null | sort | tail -1); if [ \"$s\" = activating ]; then echo 'Running now'; elif [ \"$r\" != success ]; then echo 'The last one failed'; elif [ -n \"$l\" ]; then echo \"Last: $(basename \"$l\" | sed -E 's/_(..)(..).*/, \\1:\\2/')\"; else echo 'None yet'; fi"]
        stdout: StdioCollector { onStreamFinished: root.backup = text.trim() }
    }
    Group {
        Repeater {
            model: root.facts
            Line { required property var modelData; text: modelData[0]; Label { Layout.maximumWidth: 460; text: parent.parent.modelData[1] ?? ""; color: Cfg.dim; font.pixelSize: 14 } }
        }
    }
    // Screentone itself: update.sh in the folder it was installed from.
    property var version: ({})
    property bool looking: true
    readonly property string script: 'bash "$(cat "${XDG_CONFIG_HOME:-$HOME/.config}/tay-shell/source")/update.sh" '
    function inTerminal(what) { Quickshell.execDetached(["kitty", "--hold", "--class", "tay-update", "sh", "-c", script + what]); }
    Process {
        id: check
        running: true
        command: ["sh", "-c", root.script + "check 2>/dev/null"]
        stdout: StdioCollector { onStreamFinished: { try { root.version = JSON.parse(text); } catch (e) { root.version = { why: "This copy cannot update itself" }; } root.looking = false; } }
    }
    Group {
        title: "Screentone"
        Line {
            text: "Version"
            sub: root.looking ? "Looking for something new" : root.version.why || "From " + root.version.now + (root.version.n ? "" : ", up to date")
            Btn { visible: !root.looking && !root.version.n; text: "Look again"; onClicked: { root.looking = true; check.running = true; } }
            Btn { visible: !!root.version.n; strong: true; text: "Update"; onClicked: root.inTerminal("go") }
        }
        Repeater { model: (root.version.list ?? []).slice(0, 8); Line { required property string modelData; text: modelData } }
        Line { visible: root.version.back ?? false; text: "Undo the last update"; sub: "Also brings back the settings from before it"; Btn { text: "Go back"; onClicked: root.inTerminal("back") } }
    }
    Group {
        title: "Power"
        Line { text: "Speed"; Pick { value: PowerProfiles.profile; options: [[PowerProfile.PowerSaver, "Save power"], [PowerProfile.Balanced, "Balanced"], [PowerProfile.Performance, "Fast"]]; onPicked: v => { PowerProfiles.profile = v; } } }
    }
    Group {
        title: "Look after it"
        Line { text: "Updates"; sub: "Linux and all apps"; Btn { text: "Install"; onClicked: Quickshell.execDetached(["kitty", "--hold", "sh", "-c", "if command -v paru >/dev/null; then paru; else sudo pacman -Syu; fi"]) } }
        Line { text: "Apps"; Btn { text: "Add or remove"; onClicked: Quickshell.execDetached(["octopi"]) } }
        // Only on PCs with a home-backup service of their own
        Line { visible: root.backup !== ""; text: "Home backup"; sub: root.backup; Btn { enabled: root.backup !== "Running now"; text: "Back up now"; onClicked: { Quickshell.execDetached(["systemctl", "--user", "start", "--no-block", "home-backup.service"]); root.backup = "Running now"; } } }
        Line { text: "Save every screenshot"; sub: "Off: it is only copied, and the message has a Save button"; Switch { key: "snipSave" } }
        Line { text: "First questions"; sub: "Language, keyboard, screens, bar and colours once more"; Btn { text: "Ask again"; onClicked: { Ui.page = ""; Cfg.set("welcomed", false); } } }
        Line { text: "Snapshots"; sub: "Go back to an earlier state"; Btn { text: "Open"; onClicked: Quickshell.execDetached(["btrfs-assistant"]) } }
    }
}
