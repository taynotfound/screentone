import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: root
    property var cons: []   // { uuid, type, dev, name }
    property string info: ""
    spacing: 24
    function act(verb, uuid) { run.command = ["nmcli", "connection", verb, uuid]; run.running = true; }
    property string said: ""
    // A WireGuard (.conf) or OpenVPN (.ovpn) file becomes a connection. It does not start by itself.
    Process {
        id: pick
        command: ["sh", "-c", 'f=$(zenity --file-selection --title="Choose a VPN file" --file-filter="VPN files | *.conf *.ovpn") || exit 0; case $f in *.ovpn) t=openvpn;; *) t=wireguard;; esac; o=$(LC_ALL=C nmcli connection import type $t file "$f" 2>&1) || { echo "$o" | sed "s/^Error: //" | head -1; exit; }; u=$(echo "$o" | grep -oE "[0-9a-f-]{36}" | head -1); nmcli connection modify "$u" connection.autoconnect no; nmcli connection down "$u" >/dev/null 2>&1; true']
        stdout: StdioCollector { onStreamFinished: { root.said = text.trim(); look.running = true; } }
    }
    Process { id: run; onExited: look.running = true }
    Timer { interval: 4000; running: true; repeat: true; triggeredOnStart: true; onTriggered: look.running = true }
    Process {
        id: look
        command: ["sh", "-c", "nmcli -t -f UUID,TYPE,DEVICE,NAME connection show; echo ==; d=$(ip route get 1.1.1.1 2>/dev/null | sed -n 's/.* dev \\([^ ]*\\).*/\\1/p' | head -1); [ -n \"$d\" ] && nmcli -g IP4.ADDRESS,IP4.GATEWAY,IP4.DNS device show \"$d\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const [a, b] = text.split("==\n");
                root.cons = a.trim().split("\n").map(l => l.match(/^([^:]*):([^:]*):([^:]*):(.*)$/)).filter(m => m && m[2] !== "loopback").map(m => ({ uuid: m[1], type: m[2], dev: m[3], name: m[4].replace(/\\:/g, ":") }));
                root.info = (b ?? "").trim();
            }
        }
    }
    component Fact: Label { Layout.maximumWidth: 420; color: Cfg.dim; font.family: "Maerz Mono"; font.pixelSize: 14 }
    Group {
        Line { text: "Address"; Fact { text: root.info.split("\n")[0] || "Not connected" } }
        Line { visible: root.info !== ""; text: "Router"; Fact { text: root.info.split("\n")[1] ?? "" } }
        Line { visible: root.info !== ""; text: "DNS"; Fact { text: root.info.split("\n").slice(2).join(", ") } }
    }
    Group {
        title: "Connections"
        Repeater {
            model: root.cons
            Line {
                id: row
                required property var modelData
                text: modelData.name; sub: modelData.dev ? "Connected on " + modelData.dev : "Not connected"
                Btn { text: row.modelData.dev ? "Disconnect" : "Connect"; onClicked: root.act(row.modelData.dev ? "down" : "up", row.modelData.uuid) }
            }
        }
        Line { text: "VPN"; sub: Net.vpn ? "On: " + Net.vpn.name : Net.proton ? "Proton VPN has its own app" : "From a file your VPN gave you"
            Btn { visible: Net.proton; text: "Proton VPN"; onClicked: Quickshell.execDetached(["protonvpn-app"]) }
            Btn { text: "Add a file"; onClicked: pick.running = true } }
        Line { visible: !!Net.wifi; text: "Hotspot"; sub: Net.spot ? Net.spot.name + ", password " + Net.spot.password : "Shares this PC's internet by Wi-Fi"; Switch { tip: "Hotspot"; on: !!Net.spot; enabled: !Net.busy; onToggled: Net.toggleSpot() } }
        Line { visible: !!Net.error || !!root.said; text: Net.error || root.said }
        Line { text: "Wi-Fi and more"; Btn { text: "Edit"; onClicked: Quickshell.execDetached(["kitty", "nmtui"]) } }
    }
}
