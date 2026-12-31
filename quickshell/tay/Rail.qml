import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import Quickshell.Widgets

// The bar of one screen. Settings, Bar decides its side and what is on it.
PanelWindow {
    id: rail
    readonly property var me: Cfg.bar(screen?.name)
    readonly property string side: me.side
    readonly property bool v: side === "left" || side === "right"
    visible: side !== "off"
    readonly property int pad: Cfg.s.railFloat ? Math.max(6, Cfg.s.gap) : 0
    WlrLayershell.namespace: "tay-rail"
    anchors { left: rail.side !== "right"; right: rail.side !== "left"; top: rail.side !== "bottom"; bottom: rail.side !== "top" }
    implicitWidth: Cfg.s.railSize + pad; implicitHeight: Cfg.s.railSize + pad
    exclusiveZone: Cfg.s.railSize + pad
    color: "transparent"

    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property var wins: ToplevelManager.toplevels.values
    readonly property var apps: {
        const out = Cfg.s.pinned.map(id => ({ id: id, wins: [] }));
        for (const w of wins) {
            const id = w.appId || "unknown", e = Apps.entry(id);
            let a = out.find(o => o.id === id || (e && Apps.entry(o.id) === e) || (Apps.icon(id) && Apps.icon(id) === Apps.icon(o.id)));
            if (!a) out.push(a = { id: id, wins: [] });
            a.wins.push(w);
        }
        return out.filter(o => o.wins.length || Apps.entry(o.id));   // a pinned app that is not installed stays out
    }

    // Name of the icon under the pointer. Waits a moment first, then follows without waiting.
    property var tipOn: null
    function hint(tap, on) {
        if (on) { gone.stop(); if (name.visible) tipOn = tap; else { soon.tap = tap; soon.restart(); } }
        else {   // the next icon may report first, so only forget this one
            if (soon.tap === tap) soon.stop();
            if (tipOn === tap) gone.restart();
        }
    }
    Timer { id: soon; property var tap; interval: 250; onTriggered: rail.tipOn = tap }
    Timer { id: gone; interval: 120; onTriggered: rail.tipOn = null }
    PopupWindow {
        id: name
        visible: !!rail.tipOn?.tip && Ui.open === ""
        anchor.item: rail.tipOn
        anchor.edges: rail.side === "left" ? Edges.Right : rail.side === "right" ? Edges.Left : rail.side === "top" ? Edges.Bottom : Edges.Top
        anchor.gravity: anchor.edges
        implicitWidth: Math.min(360, word.implicitWidth + 26) + (rail.v ? 14 : 0); implicitHeight: 34 + (rail.v ? 0 : 14)
        color: "transparent"
        mask: Region {}
        Rectangle {
            x: rail.side === "left" ? 14 : 0; y: rail.side === "top" ? 14 : 0
            width: parent.width - (rail.v ? 14 : 0); height: 34
            color: Cfg.bg; radius: Math.min(Cfg.s.radius, 17); border.width: 1; border.color: Cfg.line
            Label { id: word; anchors.centerIn: parent; width: Math.min(implicitWidth, 334); text: rail.tipOn?.tip ?? ""; font.pixelSize: 14 }
        }
    }

    // The parts. A part can say it has nothing to show with wanted: false.
    Component {
        id: start
        Tap { tip: "Search apps"; onClicked: Ui.toggle("launcher", rail.screen); Icon { anchors.centerIn: parent; name: "apps"; size: 26 } }
    }
    // Workspaces: a long pill is where you are, a dot has windows.
    Component {
        id: spaces
        Grid {
            padding: 8
            columns: rail.v ? 1 : 99; spacing: 8
            horizontalItemAlignment: Grid.AlignHCenter; verticalItemAlignment: Grid.AlignVCenter
            Repeater {
                model: Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === rail.monitor)
                Rectangle {
                    required property var modelData
                    readonly property bool here: modelData.active
                    width: here && !rail.v ? 24 : 8; height: here && rail.v ? 24 : 8; radius: 4
                    color: here ? Cfg.accent : modelData.urgent ? Cfg.text : Cfg.dim
                    Behavior on height { NumberAnimation { duration: Cfg.ms; easing.type: Easing.OutCubic } }
                    Behavior on width { NumberAnimation { duration: Cfg.ms; easing.type: Easing.OutCubic } }
                    MouseArea { anchors.fill: parent; anchors.margins: -5; cursorShape: Qt.PointingHandCursor; onClicked: Ui.hypr("hl.dsp.focus({ workspace = " + parent.modelData.id + " })") }
                }
            }
        }
    }
    Component {
        id: apps
        Grid {
            columns: rail.v ? 1 : 99; spacing: 4; horizontalItemAlignment: Grid.AlignHCenter; verticalItemAlignment: Grid.AlignVCenter
            Repeater {
                model: rail.apps
                Tap {
                    id: app
                    required property var modelData
                    readonly property bool focused: modelData.wins.some(w => w.activated)
                    tip: Apps.entry(modelData.id)?.name ?? modelData.id.replace(/-/g, " ").replace(/^./, c => c.toUpperCase())
                    active: focused
                    onClicked: m => {
                        const ws = modelData.wins;
                        if (!ws.length || m.button === Qt.MiddleButton) { const e = Apps.entry(modelData.id); return e && Apps.start(e); }
                        if (m.button === Qt.RightButton) return ws.forEach(w => w.close());
                        const i = ws.findIndex(w => w.activated);
                        ws[(i + 1) % ws.length].activate();
                    }
                    AppIcon { anchors.centerIn: parent; appId: app.modelData.id; size: 26 }
                    Rectangle {
                        visible: app.modelData.wins.length > 0
                        width: rail.v ? 3 : (app.focused ? 16 : 5); height: rail.v ? (app.focused ? 16 : 5) : 3; radius: 2
                        color: app.focused ? Cfg.accent : Cfg.dim
                        x: rail.v ? (rail.side === "left" ? -6 : parent.width + 3) : (parent.width - width) / 2
                        y: rail.v ? (parent.height - height) / 2 : (rail.side === "top" ? -6 : parent.height + 3)
                        Behavior on height { NumberAnimation { duration: Cfg.ms } }
                        Behavior on width { NumberAnimation { duration: Cfg.ms } }
                    }
                }
            }
        }
    }
    Component {
        id: tray
        Grid {
            columns: rail.v ? 1 : 99; spacing: 4; horizontalItemAlignment: Grid.AlignHCenter; verticalItemAlignment: Grid.AlignVCenter
            readonly property bool wanted: SystemTray.items.values.length > 0
            Repeater {
                model: SystemTray.items
                Tap {
                    id: tray
                    required property var modelData
                    implicitWidth: 32; implicitHeight: 30
                    tip: modelData.tooltipTitle || modelData.title
                    onClicked: m => {
                        if (m.button === Qt.LeftButton && !modelData.onlyMenu) return modelData.activate();
                        const p = tray.mapToItem(null, tray.width + 10, 0);
                        modelData.display(rail, p.x, p.y);
                    }
                    IconImage { anchors.centerIn: parent; implicitSize: 18; source: tray.modelData.icon }
                }
            }
        }
    }
    // Only while something runs: recording and the next timer.
    Component {
        id: live
        Grid {
            columns: rail.v ? 1 : 99; spacing: 4; horizontalItemAlignment: Grid.AlignHCenter; verticalItemAlignment: Grid.AlignVCenter
            readonly property bool wanted: Rec.on || !!Timers.first
            Tap {
                visible: Rec.on; implicitWidth: rail.v ? 40 : 66; tip: "Stop recording"; onClicked: Rec.toggle()
                Column { anchors.centerIn: parent; spacing: 4
                    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 10; height: 10; radius: 5; color: Cfg.accent }
                    Label { text: Rec.time; font.family: "Maerz Mono"; font.pixelSize: 12 } }
            }
            Tap {
                visible: !!Timers.first; implicitWidth: rail.v ? 40 : 66
                tip: Timers.first ? Timers.first.label + ", " + Timers.left(Timers.first) + " left" : ""; onClicked: Ui.toggle("panel", rail.screen)
                Column { anchors.centerIn: parent; spacing: 1
                    Icon { anchors.horizontalCenter: parent.horizontalCenter; name: Timers.first === Focus.timer && Focus.on ? "focus" : "clock"; size: 18 }
                    Label { text: Timers.first ? Timers.left(Timers.first) : ""; font.family: "Maerz Mono"; font.pixelSize: 11 } }
            }
        }
    }
    Component {
        id: claude
        Tap {
            tip: "Talk to Claude, right click to type"; active: Claude.open
            onClicked: m => m.button === Qt.RightButton ? Claude.type() : Claude.open && Claude.s.state !== "listening" ? Claude.close() : Claude.talk()
            Icon { anchors.centerIn: parent; name: "wave"; size: 26 }
        }
    }
    Component {
        id: volume
        Tap {
            tip: "Volume and more"; active: Ui.open === "panel"
            onClicked: m => m.button === Qt.RightButton ? Audio.toggleMute() : Ui.toggle("panel", rail.screen)
            wheels: true; onWheel: e => Audio.step(e.angleDelta.y > 0 ? 0.05 : -0.05)
            Icon { anchors.centerIn: parent; name: Audio.muted ? "mute" : "volume"; size: 24 }
            Rectangle { visible: Notes.unread > 0; width: 8; height: 8; radius: 4; color: Cfg.accent; anchors { top: parent.top; right: parent.right; margins: 5 } }
        }
    }
    Component {
        id: clock
        Tap {
            implicitWidth: rail.v ? 40 : 66; implicitHeight: rail.v ? 58 : 40
            tip: Qt.formatDateTime(clock.date, "dddd d MMMM, HH:mm"); active: Ui.open === "calendar"; onClicked: Ui.toggle("calendar", rail.screen)
            SystemClock { id: clock; precision: SystemClock.Minutes }
            Grid {
                anchors.centerIn: parent; columns: rail.v ? 1 : 2; spacing: 7
                DotText { text: Qt.formatTime(clock.date, "HH"); pitch: 2.6; fill: 0.84 }
                DotText { text: Qt.formatTime(clock.date, "mm"); pitch: 2.6; fill: 0.84; on: Cfg.accent }
            }
        }
    }
    Component { id: snip; BarTool { icon: "scan"; tip: "Screenshot"; onClicked: Snip.start() } }
    Component { id: record; BarTool { icon: "record"; tip: Rec.on ? "Stop recording" : "Record the screen"; active: Rec.on; onClicked: Rec.toggle() } }
    Component { id: game; BarTool { icon: "game"; tip: "Game mode"; active: Game.on; onClicked: Game.manual = !Game.manual } }
    Component { id: games; BarTool { icon: "game"; tip: "Games"; onClicked: Ui.toggle("games", rail.screen) } }
    Component { id: windows; BarTool { icon: "screens"; tip: "All workspaces"; onClicked: Ui.toggle("overview", rail.screen) } }
    Component { id: clips; BarTool { icon: "clipboard"; tip: "Copied before"; onClicked: Ui.toggle("clipboard", rail.screen) } }
    Component { id: settings; BarTool { icon: "settings"; tip: "Settings"; onClicked: Ui.page = Ui.lastPage } }
    Component { id: power; BarTool { icon: "lock"; tip: "Lock"; onClicked: Sfx.lock() } }
    Component { id: gap; Item {} }
    readonly property var parts: ({ start: start, spaces: spaces, apps: apps, gap: gap, tray: tray, live: live, claude: claude, volume: volume, clock: clock, snip: snip, record: record, game: game, games: games, windows: windows, clips: clips, settings: settings, lock: power })

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: rail.side === "left" || !rail.v ? rail.pad : 0
        anchors.rightMargin: rail.side === "right" || !rail.v ? rail.pad : 0
        anchors.topMargin: rail.side === "top" || rail.v ? rail.pad : 0
        anchors.bottomMargin: rail.side === "bottom" || rail.v ? rail.pad : 0
        color: Cfg.bg
        radius: Cfg.s.railFloat ? Cfg.s.radius : 0
        border.width: Cfg.s.railFloat ? 1 : 0; border.color: Cfg.line
        Rectangle {
            visible: !Cfg.s.railFloat; color: Cfg.line
            width: rail.v ? 1 : parent.width; height: rail.v ? parent.height : 1
            x: rail.side === "left" ? parent.width - 1 : 0; y: rail.side === "top" ? parent.height - 1 : 0
        }

        MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: { Ui.barScreen = rail.screen.name; Ui.page = "bar"; } }   // empty spot: change this bar
        GridLayout {
            anchors.fill: parent
            anchors.margins: 8
            flow: rail.v ? GridLayout.TopToBottom : GridLayout.LeftToRight
            rows: rail.v ? 99 : 1; columns: rail.v ? 1 : 99
            rowSpacing: 4; columnSpacing: 4
            Repeater {
                model: rail.me.items.filter(i => rail.parts[i])
                Loader {
                    required property string modelData
                    readonly property bool gap: modelData === "gap"
                    sourceComponent: rail.parts[modelData]
                    visible: item?.wanted ?? true
                    Layout.alignment: Qt.AlignCenter; Layout.fillHeight: gap && rail.v; Layout.fillWidth: gap && !rail.v
                }
            }
        }
    }
}
