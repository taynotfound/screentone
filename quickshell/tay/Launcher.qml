import QtQuick
import Quickshell
import Quickshell.Io

// Command bar: apps and system actions, best match first. Also sums ("12*4"), timers ("timer 10 tea") and emoji (":fire").
Overlay {
    id: root
    name: "launcher"
    readonly property var actions: [
        { name: "Lock", icon: "lock", run: () => Sfx.lock() },
        { name: "Restart", icon: "restart", run: () => Ui.sh("systemctl reboot") },
        { name: "Shut down", icon: "power", run: () => Ui.sh("systemctl poweroff") },
        { name: "Log out", icon: "logout", run: () => Ui.hypr("hl.dsp.exit()") },
        { name: "All workspaces", icon: "screens", run: () => Ui.open = "overview" },
        { name: "Record the screen", icon: "record", run: () => Rec.toggle() },
        { name: "Copy text from the screen", icon: "scan", run: () => Ui.tool("text") },
        { name: "Pick a colour", icon: "drop", run: () => Ui.tool("color") },
        { name: "Games", icon: "game", run: () => Ui.open = "games" },
        { name: "Game mode", icon: "game", run: () => Game.manual = !Game.manual },
        { name: "Focus", icon: "focus", run: () => Focus.toggle() },
        { name: "Undo an update", icon: "back", run: () => Ui.page = "undo" },
        { name: "Easier to use", icon: "access", run: () => Ui.page = "access" },
        { name: "Emoji", icon: "smile", run: () => { Ui.start = ":"; Ui.open = "launcher"; } },
        { name: "Clipboard history", icon: "clipboard", run: () => Ui.open = "clipboard" },
        { name: "Change the look", icon: "look", run: () => Ui.page = "look" },
        { name: "Keyboard shortcuts", icon: "terminal", run: () => Ui.open = "keys" }
    ]
    readonly property string query: input.text.trim().toLowerCase()
    function score(name, extra) {
        const n = name.toLowerCase();
        if (!query) return 1;
        if (n.startsWith(query)) return 4;
        if (n.split(/[\s-]+/).some(w => w.startsWith(query))) return 3;
        if (n.includes(query)) return 2;
        return extra.toLowerCase().includes(query) ? 1 : 0;
    }
    readonly property bool sum: /^=/.test(query) || (/^[\d(.,-]/.test(query) && /[-+*\/^]\s*[\d(.,]|%\s*(of\s+|\*\s*)[\d(.,]|\d\s*[a-z€$]+\d?\s+(to|in)\s+[a-z€$]/.test(query))
    property string answer: ""
    onQueryChanged: { answer = ""; if (sum) calc.restart(); else calc.stop(); }
    Timer { id: calc; interval: 120; onTriggered: { qalc.running = false; qalc.command = ["qalc", "-t", "--", root.query.replace(/^=/, "").replace(/\bof\b/g, "*")]; qalc.running = true; } }
    Process { id: qalc; stdout: StdioCollector { onStreamFinished: root.answer = text.trim().split("\n").pop() } }
    FileView { id: faces; path: Quickshell.shellPath("emoji.txt"); preload: false }
    function emoji(q) {
        const words = q.split(/\s+/).filter(w => w);
        return faces.text().split("\n").filter(l => l && words.every(w => l.includes(w)))
            .map(l => { const i = l.indexOf(" "), n = l.slice(i + 1).split("|")[0]; return { n: n, face: l.slice(0, i), s: n === q.trim() ? 0 : l.slice(i + 1).split(/[ |]/).includes(words[0]) ? 1 : 2 }; })
            .sort((a, b) => a.s - b.s || (q.trim() ? a.n.length - b.n.length : 0)).slice(0, 7)
            .map(e => ({ name: e.n.replace(/^./, c => c.toUpperCase()), sub: "", act: { face: e.face, run: () => Ui.sh("printf %s '" + e.face + "' | wl-copy; sleep 0.15; wtype '" + e.face + "'") } }));
    }
    readonly property var results: {
        if (!shown) return [];
        if (query.startsWith(":")) return emoji(query.slice(1));
        const tm = query.match(/^timer\s+(.+)$/) ? Timers.parse(input.text.trim().slice(6).trim()) : null;
        if (tm) return [{ name: (tm.label || "Timer") + ", " + (tm.seconds % 60 ? tm.seconds + " seconds" : tm.seconds / 60 + (tm.seconds === 60 ? " minute" : " minutes")), sub: "Enter starts it", act: { icon: "clock", run: () => Timers.add(tm.seconds, tm.label) } }];
        if (sum) return answer ? [{ name: answer, sub: "Enter copies", act: { icon: "sum", run: () => Quickshell.execDetached(["wl-copy", "--", answer]) } }] : [];
        const pins = Cfg.s.pinned.map(p => Apps.entry(p));
        const out = DesktopEntries.applications.values.filter(e => !e.noDisplay)
            .map(e => ({ e: e, s: score(e.name, (e.genericName ?? "") + " " + (e.keywords ?? []).join(" ")) })).filter(r => r.s > 0)
            .map(({ e, s }) => ({ s: s + (pins.includes(e) ? 0.5 : 0), name: e.name, sub: e.genericName || e.comment || "", app: e }));
        if (query) for (const a of [...actions, ...Layouts.list.map(l => ({ name: "Layout " + l.name, icon: "layout", run: () => Layouts.open(l.name) }))]) out.push({ s: score(a.name, "") , name: a.name, sub: "", act: a });
        return out.filter(r => r.s > 0).sort((a, b) => b.s - a.s || a.name.localeCompare(b.name)).slice(0, 7);
    }
    function go(r) { if (!r) return; Ui.open = ""; r.app ? Apps.start(r.app) : r.act.run(); }
    onShownChanged: if (shown) { input.text = Ui.start; Ui.start = ""; list.currentIndex = 0; input.forceActiveFocus(); }

    card.width: 620
    card.height: 64 + (list.count ? list.count * 48 + 12 : query ? 52 : 0)
    card.x: (width - card.width) / 2
    card.y: height * 0.2

    Text { id: sign; x: 22; y: 0; height: 64; verticalAlignment: Text.AlignVCenter; text: ">"; color: Cfg.accent; font.family: "Maerz Mono"; font.pixelSize: 22; font.bold: true }
    TextInput {
        id: input
        x: 48; width: parent.width - 70; height: 64; verticalAlignment: Text.AlignVCenter
        color: Cfg.text; selectionColor: Cfg.accent; font.family: "Maerz"; font.pixelSize: 20; clip: true
        onTextChanged: list.currentIndex = 0
        onAccepted: root.go(root.results[list.currentIndex])
        Keys.onEscapePressed: Ui.open = ""
        Keys.onDownPressed: list.incrementCurrentIndex()
        Keys.onUpPressed: list.decrementCurrentIndex()
        Keys.onTabPressed: list.incrementCurrentIndex()
        cursorDelegate: Rectangle { width: 10; color: Cfg.accent; opacity: 0.85; visible: input.cursorVisible }
        Label { visible: !input.text; anchors.verticalCenter: parent.verticalCenter; x: 16; text: "Open something"; color: Cfg.dim; font.pixelSize: 20 }
    }
    Rectangle { visible: root.card.height > 64; x: 1; y: 63; width: parent.width - 2; height: 1; color: Cfg.line }
    Label { visible: root.query && !list.count; x: 22; y: 64; height: 52; verticalAlignment: Text.AlignVCenter; text: "Nothing called that"; color: Cfg.dim }
    ListView {
        id: list
        x: 6; y: 70; width: parent.width - 12; height: count * 48; interactive: false
        model: root.results
        delegate: Rectangle {
            required property var modelData
            required property int index
            readonly property bool cur: ListView.isCurrentItem
            width: list.width; height: 48; radius: Math.max(0, Cfg.s.radius - 5); color: cur ? Cfg.line : "transparent"
            AppIcon { x: 12; anchors.verticalCenter: parent.verticalCenter; visible: !!parent.modelData.app; appId: parent.modelData.app?.id ?? ""; fallback: parent.modelData.app?.icon ?? ""; size: 26 }
            Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; visible: !!parent.modelData.act; name: parent.modelData.act?.icon ?? ""; size: 26 }
            Text { x: 12; width: 26; horizontalAlignment: Text.AlignHCenter; anchors.verticalCenter: parent.verticalCenter; text: parent.modelData.act?.face ?? ""; font.family: "Noto Color Emoji"; font.pixelSize: 22 }
            Label { id: nm; x: 52; anchors.verticalCenter: parent.verticalCenter; text: parent.modelData.name; font.pixelSize: 16; font.weight: Font.Medium }
            Label { anchors { left: nm.right; leftMargin: 12; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } text: parent.modelData.sub; color: Cfg.dim; font.pixelSize: 14 }
            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: list.currentIndex = parent.index; onClicked: root.go(parent.modelData) }
        }
    }
}
