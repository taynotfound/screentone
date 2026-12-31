import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

GridLayout {
    id: root
    property var facts: []
    property string backup: ""
    columns: 2; rowSpacing: 14; columnSpacing: 10
    Process {
        running: true
        command: ["sh", "-c", ". /etc/os-release; echo \"Flavour|Screentone, unofficial\"; echo \"System|$PRETTY_NAME, Linux $(uname -r)\"; echo \"Computer name|$(uname -n)\"; echo \"Processor|$(sed -n 's/^model name.*: //p' /proc/cpuinfo | head -1)\"; g=$(nvidia-smi --query-gpu=name,driver_version --format=csv,noheader 2>/dev/null | sed 's/, /, driver /'); [ -n \"$g\" ] && echo \"Graphics|$g\"; echo \"Memory|$(awk '/MemTotal/{printf \"%.0f GB\", $2/1048576}' /proc/meminfo)\"; df -B GB --output=target,avail,size -x tmpfs -x devtmpfs -x efivarfs 2>/dev/null | awk 'function n(x){x+=0; return x<1000 ? x\" GB\" : sprintf(\"%.1f TB\", x/1000)} $1==\"/\"{print \"System disk|\"n($2)\" free of \"n($3)} $1~/^\\/run\\/media/{print \"Drive|\"n($2)\" free of \"n($3)}'; echo \"Running for|$(uptime -p | sed 's/^up //')\""]
        stdout: StdioCollector { onStreamFinished: root.facts = text.trim().split("\n").map(l => l.split("|")) }
    }
    Repeater {
        model: root.facts
        RowLayout { required property var modelData; Layout.columnSpan: 2; spacing: 10
            Name { text: parent.modelData[0] } Label { topPadding: 7; Layout.maximumWidth: 480; text: parent.modelData[1] ?? "" } }
    }
    Name { text: "Power" }
    Pick { value: PowerProfiles.profile; options: [[PowerProfile.PowerSaver, "Save power"], [PowerProfile.Balanced, "Balanced"], [PowerProfile.Performance, "Fast"]]; onPicked: v => { PowerProfiles.profile = v; } }
    Head { text: "Look after it" }
    Name { text: "Updates" } Btn { text: "Install updates"; onClicked: Quickshell.execDetached(["kitty", "--hold", "sh", "-c", "if command -v paru >/dev/null; then paru; else sudo pacman -Syu; fi"]) }
    Name { text: "Apps" } Btn { text: "Install or remove apps"; onClicked: Quickshell.execDetached(["octopi"]) }
    // Only on PCs with a home-backup service of their own
    Name { visible: root.backup !== ""; text: "Home backup" }
    RowLayout { visible: root.backup !== ""; spacing: 12
        Btn { enabled: root.backup !== "Running now"; text: "Back up now"; onClicked: { Quickshell.execDetached(["systemctl", "--user", "start", "--no-block", "home-backup.service"]); root.backup = "Running now"; } }
        Label { text: root.backup; color: Cfg.dim; font.pixelSize: 14 } }
    Process {
        running: true
        command: ["sh", "-c", "systemctl --user cat home-backup.service >/dev/null 2>&1 || exit 0; s=$(systemctl --user show home-backup.service -p ActiveState --value); r=$(systemctl --user show home-backup.service -p Result --value); l=$(ls -d /run/media/\"$USER\"/*/home-backups/20*_* 2>/dev/null | sort | tail -1); if [ \"$s\" = activating ]; then echo 'Running now'; elif [ \"$r\" != success ]; then echo 'The last one failed'; elif [ -n \"$l\" ]; then echo \"Last: $(basename \"$l\" | sed -E 's/_(..)(..).*/, \\1:\\2/')\"; else echo 'None yet'; fi"]
        stdout: StdioCollector { onStreamFinished: root.backup = text.trim() }
    }
    Name { text: "Snapshots" } Btn { text: "Go back to an earlier state"; onClicked: Quickshell.execDetached(["btrfs-assistant"]) }
}
