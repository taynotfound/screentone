pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// VPN and hotspot, for the quick panel and Settings, Network. Looks only while one of them is open.
Singleton {
    id: root
    property var vpns: []        // { uuid, name, on }
    property bool proton: false  // Proton VPN's app is installed
    property string wifi: ""     // the Wi-Fi card that can make a hotspot
    property var spot: null      // { name, password } while the hotspot runs
    property bool busy: false
    property string error: ""
    readonly property var vpn: vpns.find(v => v.on) ?? null
    readonly property bool hasVpn: vpns.length > 0 || proton
    readonly property bool watched: Ui.open === "panel" || Ui.page === "network"
    // The one that is on, else the one used last.
    function toggleVpn() {
        if (vpn?.name.startsWith("ProtonVPN") || (!vpn && !vpns.length)) return Quickshell.execDetached(["protonvpn-app"]);   // its kill switch must know
        const v = vpn ?? vpns[0]; act(["nmcli", "connection", v.on ? "down" : "up", v.uuid]);
    }
    function toggleSpot() { act(spot ? ["nmcli", "connection", "down", "Hotspot"] : ["nmcli", "device", "wifi", "hotspot", "ifname", wifi, "con-name", "Hotspot"]); }
    function act(cmd) { if (busy) return; error = ""; busy = true; run.command = cmd; run.running = true; }
    Process {
        id: run
        stderr: StdioCollector { id: said }
        onExited: code => { root.busy = false; if (code) root.error = said.text.trim().replace(/^Error: /, "").split("\n")[0]; look.running = true; }
    }
    Timer { running: root.watched; interval: 4000; repeat: true; triggeredOnStart: true; onTriggered: look.running = true }
    Process {
        id: look
        command: ["bash", Quickshell.shellPath("net.sh")]
        stdout: StdioCollector { onStreamFinished: { try { const r = JSON.parse(text); root.vpns = r.vpns; root.proton = r.proton; root.wifi = r.wifi; root.spot = r.spot; } catch (e) { console.warn("net.sh:", text); } } }
    }
}
