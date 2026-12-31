import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

GridLayout {
    id: root
    property var cons: []   // { uuid, type, dev, name }
    property string info: ""
    columns: 2; rowSpacing: 14; columnSpacing: 10
    function act(verb, uuid) { run.command = ["nmcli", "connection", verb, uuid]; run.running = true; }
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
    Name { text: "Address" } Label { Layout.fillWidth: true; topPadding: 7; text: root.info.split("\n")[0] || "Not connected"; font.family: "Maerz Mono"; font.pixelSize: 14 }
    Name { text: "Router" } Label { Layout.fillWidth: true; topPadding: 7; text: root.info.split("\n")[1] ?? ""; font.family: "Maerz Mono"; font.pixelSize: 14 }
    Name { text: "DNS" } Label { Layout.fillWidth: true; topPadding: 7; text: root.info.split("\n").slice(2).join(", "); font.family: "Maerz Mono"; font.pixelSize: 14 }
    Head { text: "Connections" }
    Repeater {
        model: root.cons
        Rectangle {
            id: row
            required property var modelData
            Layout.columnSpan: 2; Layout.fillWidth: true; implicitHeight: 52; color: Cfg.raised; radius: Cfg.s.radius
            Label { x: 14; y: 8; width: parent.width - 180; text: row.modelData.name; font.weight: Font.Medium }
            Label { x: 14; y: 28; color: Cfg.dim; font.pixelSize: 13; text: row.modelData.dev ? "Connected on " + row.modelData.dev : "Not connected" }
            Btn { anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter } text: row.modelData.dev ? "Disconnect" : "Connect"; onClicked: root.act(row.modelData.dev ? "down" : "up", row.modelData.uuid) }
        }
    }
    Name { text: "" } Btn { text: "Edit connections and Wi-Fi"; onClicked: Quickshell.execDetached(["kitty", "nmtui"]) }
}
