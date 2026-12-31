import QtQuick
import Quickshell
import Quickshell.Wayland

// The frozen screen of the screenshot tool, one per monitor.
PanelWindow {
    id: win
    readonly property string me: screen?.name ?? ""
    readonly property bool mine: Snip.has && Snip.where === me     // the area is on this screen
    readonly property rect sel: mine ? Snip.sel : Qt.rect(0, 0, 0, 0)
    property var draft: null       // being drawn
    property string tipText: ""
    function hint(item, on) { tipText = on ? item.tip : ""; }
    visible: Snip.on
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "tay-snip"
    WlrLayershell.keyboardFocus: Snip.on && Snip.at === me ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "black"
    onVisibleChanged: { draft = null; tipText = ""; if (visible) stage.forceActiveFocus(); }

    function write() {   // put the typed words on the picture
        if (draft?.kind === "text" && typed.text.trim()) Snip.add({ kind: "text", ink: draft.ink, pts: draft.pts, text: typed.text.trim() });
        draft = null; typed.text = ""; stage.forceActiveFocus();
    }
    Connections {
        target: Snip
        function onFinish(how) {
            if (!win.mine) return;
            win.write();
            const s = Qt.rect(Snip.sel.x, Snip.sel.y, Snip.sel.width, Snip.sel.height), dpr = win.devicePixelRatio, x = win.screen.x + s.x, y = win.screen.y + s.y;
            const forever = how === "save" || how === "copy" && Cfg.s.snipSave;
            const file = forever ? Cfg.home + "/Pictures/Screenshots/" + Qt.formatDateTime(new Date(), "yyyy-MM-dd HH-mm-ss") + ".png" : Quickshell.env("XDG_RUNTIME_DIR") + "/tay-pin-" + Date.now() + ".png";
            Qt.callLater(() => art.grabToImage(r => {
                const ok = r.saveToFile(file);
                Snip.close();
                if (!ok) return Quickshell.execDetached(["notify-send", "-a", "Screenshot", "-u", "critical", "Could not save the picture", file]);
                if (forever || how === "copy") Snip.keep(file, how === "copy" ? (forever ? "shot" : "copied") : "saved");
                else if (how === "pin") Snip.pin(file, x, y, s.width, s.height);
                else Quickshell.execDetached(["bash", Quickshell.shellPath("tools.sh"), "text", file]);
            }, Qt.size(Math.round(s.width * dpr), Math.round(s.height * dpr))));
        }
    }
    function record(gif) { const s = Snip.sel, a = `${win.screen.x + s.x},${win.screen.y + s.y} ${s.width}x${s.height}`; Snip.close(); Rec.start(a, gif); }

    Item {
        id: stage
        anchors.fill: parent; focus: true
        Keys.onPressed: e => {
            const ctrl = e.modifiers & Qt.ControlModifier, big = e.modifiers & Qt.ShiftModifier, s = Snip.sel;
            e.accepted = true;
            const far = ctrl ? 10 : 1, dx = (e.key === Qt.Key_Right) - (e.key === Qt.Key_Left), dy = (e.key === Qt.Key_Down) - (e.key === Qt.Key_Up);
            if (e.key === Qt.Key_Escape) { if (Snip.tool) Snip.tool = ""; else Snip.close(); }
            else if (ctrl && e.key === Qt.Key_Z) Snip.undo();
            else if (ctrl && e.key === Qt.Key_S) { if (Snip.has) Snip.finish("save"); }
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || ctrl && e.key === Qt.Key_C) { if (!Snip.has) Snip.pick(win.me, 0, 0, win.width, win.height); Snip.finish("copy"); }
            else if (e.key === Qt.Key_A || e.key === Qt.Key_Space) Snip.pick(win.me, 0, 0, win.width, win.height);
            else if ((dx || dy) && win.mine) {
                if (big) Snip.sel = Qt.rect(s.x, s.y, Math.max(8, Math.min(win.width - s.x, s.width + dx * far)), Math.max(8, Math.min(win.height - s.y, s.height + dy * far)));
                else Snip.sel = Qt.rect(Math.max(0, Math.min(win.width - s.width, s.x + dx * far)), Math.max(0, Math.min(win.height - s.height, s.y + dy * far)), s.width, s.height);
            } else { const t = tools.find(t => t[3] === e.text); if (t && Snip.has) Snip.tool = Snip.tool === t[0] ? "" : t[0]; }
        }
        readonly property var tools: [["pen", "pen", "Pen", "p"], ["arrow", "arrow", "Arrow", "w"], ["box", "box", "Box", "b"], ["marker", "marker", "Marker", "m"], ["number", "number", "Number", "n"], ["text", "text", "Write", "t"], ["hide", "hide", "Hide", "h"]]

        Image { id: frozen; anchors.fill: parent; source: Snip.on ? "file://" + Snip.dir + "/" + win.me + ".ppm" : ""; asynchronous: false }
        Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.5 }

        // The window under the mouse, bright, until an area is chosen.
        readonly property var under: !Snip.has && Snip.at === win.me && !mouse.pressed ? Snip.windows.find(w => { const x = mouse.mouseX + win.screen.x, y = mouse.mouseY + win.screen.y; return x >= w.x && x < w.x + w.w && y >= w.y && y < w.y + w.h; }) ?? null : null
        function local(w) { const x = Math.max(0, w.x - win.screen.x), y = Math.max(0, w.y - win.screen.y); return Qt.rect(x, y, Math.min(win.width, w.x - win.screen.x + w.w) - x, Math.min(win.height, w.y - win.screen.y + w.h) - y); }
        readonly property rect shown: win.mine ? win.sel : under ? local(under) : Qt.rect(0, 0, 0, 0)
        Item {
            id: art   // becomes the picture
            x: stage.shown.x; y: stage.shown.y; width: stage.shown.width; height: stage.shown.height; clip: true
            Item {
                x: -art.x; y: -art.y; width: win.width; height: win.height
                Image { anchors.fill: parent; source: frozen.source }
                Repeater { model: win.mine ? Snip.marks : []; SnipMark { required property var modelData; m: modelData; photo: frozen } }
                Loader { anchors.fill: parent; active: !!win.draft && win.draft.kind !== "text"; sourceComponent: SnipMark { m: win.draft; photo: frozen } }
            }
        }
        Rectangle { visible: art.width > 0; x: art.x - 2; y: art.y - 2; width: art.width + 4; height: art.height + 4; color: "transparent"; border.width: 2; border.color: Cfg.accent }
        Repeater {   // grips: the four corners, as dots
            model: win.mine && !Snip.tool ? [[0, 0], [1, 0], [0, 1], [1, 1]] : []
            Rectangle { required property var modelData; width: 12; height: 12; radius: 6; color: Cfg.accent; border.width: 2; border.color: Cfg.bg; x: art.x + art.width * modelData[0] - 6; y: art.y + art.height * modelData[1] - 6 }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent; hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            property string doing: ""
            property point from
            property rect was
            function edge(x, y) {   // which sides of the area the mouse is on
                const s = win.sel, r = 9; if (!win.mine || x < s.x - r || x > s.right + r || y < s.y - r || y > s.bottom + r) return "";
                return (Math.abs(x - s.x) <= r ? "l" : Math.abs(x - s.right) <= r ? "r" : "") + (Math.abs(y - s.y) <= r ? "t" : Math.abs(y - s.bottom) <= r ? "b" : "");
            }
            function inside(x, y) { const s = win.sel; return win.mine && x >= s.x && x < s.right && y >= s.y && y < s.bottom; }
            readonly property string over: pressed ? "" : edge(mouseX, mouseY)
            cursorShape: Snip.tool ? Qt.CrossCursor : ["lt", "rb"].includes(over) ? Qt.SizeFDiagCursor : ["rt", "lb"].includes(over) ? Qt.SizeBDiagCursor : over === "l" || over === "r" ? Qt.SizeHorCursor : over ? Qt.SizeVerCursor : inside(mouseX, mouseY) ? Qt.SizeAllCursor : Qt.CrossCursor
            onEntered: Snip.at = win.me
            onPressed: m => {
                Snip.at = win.me;
                if (m.button === Qt.RightButton) { if (Snip.tool) Snip.tool = ""; else if (Snip.has) { Snip.marks = []; Snip.sel = Qt.rect(0, 0, 0, 0); } else Snip.close(); return; }
                from = Qt.point(m.x, m.y); was = win.sel;
                if (win.draft) win.write();
                if (Snip.tool && win.mine) {
                    const base = { kind: Snip.tool, ink: Qt.color(String(Snip.ink)), pts: [Qt.point(m.x, m.y), Qt.point(m.x, m.y)] };
                    if (Snip.tool === "number") { Snip.add(Object.assign(base, { text: String(Snip.nextNumber) })); doing = ""; }
                    else if (Snip.tool === "text") { win.draft = base; typed.forceActiveFocus(); doing = ""; }
                    else { win.draft = base; doing = "draw"; }
                } else { const e = edge(m.x, m.y); doing = e ? "size " + e : inside(m.x, m.y) ? "move" : "new"; }
            }
            onPositionChanged: m => {
                Snip.at = win.me;
                if (!pressed || !doing) return;
                const x = Math.max(0, Math.min(win.width, m.x)), y = Math.max(0, Math.min(win.height, m.y));
                if (doing === "draw") {
                    const d = win.draft, p = Qt.point(x, y);
                    win.draft = { kind: d.kind, ink: d.ink, pts: d.kind === "pen" || d.kind === "marker" ? [...d.pts, p] : [d.pts[0], p] };
                } else if (doing === "move") Snip.sel = Qt.rect(Math.round(Math.max(0, Math.min(win.width - was.width, was.x + x - from.x))), Math.round(Math.max(0, Math.min(win.height - was.height, was.y + y - from.y))), was.width, was.height);
                else if (doing === "new") { if (Math.abs(x - from.x) + Math.abs(y - from.y) < 6) return; if (Snip.marks.length) Snip.marks = []; between(from.x, from.y, x, y); }
                else { const e = doing.slice(5); between(e.includes("l") ? x : was.x, e.includes("t") ? y : was.y, e.includes("l") ? was.right : e.includes("r") ? x : was.right, e.includes("t") ? was.bottom : e.includes("b") ? y : was.bottom); }
            }
            function between(x1, y1, x2, y2) { Snip.pick(win.me, Math.round(Math.min(x1, x2)), Math.round(Math.min(y1, y2)), Math.max(1, Math.round(Math.abs(x1 - x2))), Math.max(1, Math.round(Math.abs(y1 - y2)))); }
            onReleased: m => {
                if (doing === "draw") { const p = win.draft.pts; if (p.length > 2 || Math.abs(p[0].x - p[1].x) + Math.abs(p[0].y - p[1].y) > 4) Snip.add(win.draft); win.draft = null; }
                else if (doing === "new" && Math.abs(m.x - from.x) + Math.abs(m.y - from.y) < 6) {   // a click: the window, or the whole screen
                    const x = m.x + win.screen.x, y = m.y + win.screen.y, w = Snip.windows.find(w => x >= w.x && x < w.x + w.w && y >= w.y && y < w.y + w.h), r = w ? stage.local(w) : Qt.rect(0, 0, win.width, win.height);
                    Snip.marks = []; Snip.pick(win.me, r.x, r.y, r.width, r.height);
                }
                doing = "";
            }
            onDoubleClicked: m => { if (m.button === Qt.LeftButton && Snip.has && !Snip.tool) Snip.finish("copy"); }
        }
        TextInput {
            id: typed
            visible: win.draft?.kind === "text"; x: win.draft ? win.draft.pts[0].x : 0; y: win.draft ? win.draft.pts[0].y - 16 : 0; width: Math.max(20, contentWidth + 8)
            color: win.draft?.ink ?? Cfg.accent; font.family: "Maerz"; font.pixelSize: 26; font.weight: Font.DemiBold; selectionColor: Cfg.accent
            Keys.onReturnPressed: win.write()
            Keys.onEnterPressed: win.write()
            Keys.onEscapePressed: { text = ""; win.write(); }
            Rectangle { z: -1; anchors { fill: parent; margins: -4 } color: "#40000000"; radius: 6 }
        }

        // Close-up, to hit the edge exactly.
        Rectangle {
            id: loupe
            visible: Snip.at === win.me && !Snip.tool && (!Snip.has || mouse.pressed && mouse.doing !== "move") && mouse.containsMouse
            x: mouse.mouseX + 24 + width > win.width ? mouse.mouseX - 24 - width : mouse.mouseX + 24
            y: mouse.mouseY + 24 + height > win.height ? mouse.mouseY - 24 - height : mouse.mouseY + 24
            width: 126; height: 126; radius: Cfg.s.radius; color: Cfg.bg; border.width: 1; border.color: Cfg.line
            ShaderEffectSource { anchors { fill: parent; margins: 3 } sourceItem: loupe.visible ? frozen : null; smooth: false; sourceRect: Qt.rect(Math.floor(mouse.mouseX) - 7, Math.floor(mouse.mouseY) - 7, 15, 15) }
            Rectangle { anchors.centerIn: parent; width: 10; height: 10; color: "transparent"; border.width: 2; border.color: Cfg.accent }
        }
        Rectangle {
            visible: !Snip.has && Snip.at === win.me && !mouse.pressed
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 48 }
            width: help.implicitWidth + 36; height: 44; radius: Cfg.s.radius; color: Cfg.bg; border.width: 1; border.color: Cfg.line
            Label { id: help; anchors.centerIn: parent; text: "Drag an area, or click a window.   Space  whole screen   Enter  copy it all   Esc  close"; font.pixelSize: 14; color: Cfg.dim }
        }

        // Size, then the tools. They stay on the screen, also when the area fills it.
        Label { visible: win.mine; x: Math.max(8, art.x); y: art.y > 30 ? art.y - 26 : art.y + 8; text: win.sel.width + " × " + win.sel.height; font.family: "Maerz Mono"; font.pixelSize: 14; style: Text.Outline; styleColor: Cfg.bg }
        Rectangle {
            id: bar
            visible: win.mine && !mouse.pressed
            width: row.implicitWidth + 16; height: 56; radius: Cfg.s.radius; color: Cfg.bg; border.width: 1; border.color: Cfg.line
            x: Math.max(8, Math.min(win.width - width - 8, art.x + (art.width - width) / 2))
            y: art.y + art.height + 12 + height < win.height ? art.y + art.height + 12 : art.y > height + 44 ? art.y - height - 34 : win.height - height - 40
            MouseArea { anchors.fill: parent; hoverEnabled: true }
            component Act: Tap { property string icon; Icon { anchors.centerIn: parent; name: parent.parent.icon } }
            component Gap: Item { width: 13; height: 40; Rectangle { anchors.centerIn: parent; width: 1; height: 24; color: Cfg.line } }
            Row {
                id: row
                anchors.centerIn: parent; spacing: 2
                Repeater { model: stage.tools; Act { required property var modelData; icon: modelData[1]; tip: modelData[2] + "  (" + modelData[3].toUpperCase() + ")"; active: Snip.tool === modelData[0]; border.width: active ? 2 : 0; border.color: Cfg.accent; onClicked: { win.write(); Snip.tool = active ? "" : modelData[0]; } } }
                Gap {}
                Repeater {
                    model: [String(Cfg.accent), "#ff4d4d", "#ffd23f", "#4ade80", "#f2f2f2", "#161618"]
                    Tap { id: dot; required property string modelData; implicitWidth: 28; tip: ["Accent", "Red", "Yellow", "Green", "White", "Black"][["#ff4d4d", "#ffd23f", "#4ade80", "#f2f2f2", "#161618"].indexOf(modelData) + 1]; onClicked: Snip.ink = modelData
                        Rectangle { readonly property bool on: Qt.colorEqual(Snip.ink, dot.modelData); anchors.centerIn: parent; width: on ? 22 : 14; height: width; radius: width / 2; color: dot.modelData; border.width: on || dot.modelData === "#161618" ? 2 : 0; border.color: Cfg.text } }
                }
                Gap {}
                Act { icon: "undo"; tip: "Undo  (Ctrl Z)"; enabled: Snip.marks.length > 0; opacity: enabled ? 1 : 0.35; onClicked: Snip.undo() }
                Act { icon: "scan"; tip: "Copy the text in it"; onClicked: Snip.finish("text") }
                Act { icon: "pin"; tip: "Pin it to the screen"; onClicked: Snip.finish("pin") }
                Act { icon: "record"; tip: "Record this area"; onClicked: win.record(false) }
                Act { icon: "gif"; tip: "Record a GIF"; onClicked: win.record(true) }
                Gap {}
                Act { icon: "close"; tip: "Close  (Esc)"; onClicked: Snip.close() }
                Act { icon: "save"; tip: "Save only  (Ctrl S)"; onClicked: Snip.finish("save") }
                Act { icon: "check"; tip: Cfg.s.snipSave ? "Copy and save  (Enter)" : "Copy  (Enter)"; onClicked: Snip.finish("copy") }
            }
            Rectangle {
                visible: !!win.tipText; anchors.horizontalCenter: parent.horizontalCenter; y: bar.y + bar.height + 34 < win.height ? parent.height + 5 : -31
                width: tl.implicitWidth + 20; height: 26; radius: Math.min(Cfg.s.radius, 13); color: Cfg.raised
                Label { id: tl; anchors.centerIn: parent; text: win.tipText; font.pixelSize: 13 }
            }
        }
    }
}
