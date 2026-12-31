import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import Quickshell.Widgets

// The slim rail: start, workspaces, apps, tray, status, clock.
PanelWindow {
    id: rail
    readonly property bool v: Cfg.vertical
    readonly property bool main: screen === Ui.mainScreen
    readonly property int pad: Cfg.s.railFloat ? Math.max(6, Cfg.s.gap) : 0
    WlrLayershell.namespace: "tay-rail"
    anchors { left: Cfg.s.rail !== "right"; right: Cfg.s.rail !== "left"; top: Cfg.s.rail !== "bottom"; bottom: Cfg.s.rail !== "top" }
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
        return out;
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
        anchor.edges: Cfg.s.rail === "left" ? Edges.Right : Cfg.s.rail === "right" ? Edges.Left : Cfg.s.rail === "top" ? Edges.Bottom : Edges.Top
        anchor.gravity: anchor.edges
        implicitWidth: Math.min(360, word.implicitWidth + 26) + (rail.v ? 14 : 0); implicitHeight: 34 + (rail.v ? 0 : 14)
        color: "transparent"
        mask: Region {}
        Rectangle {
            x: Cfg.s.rail === "left" ? 14 : 0; y: Cfg.s.rail === "top" ? 14 : 0
            width: parent.width - (rail.v ? 14 : 0); height: 34
            color: Cfg.bg; radius: Math.min(Cfg.s.radius, 17); border.width: 1; border.color: Cfg.line
            Label { id: word; anchors.centerIn: parent; width: Math.min(implicitWidth, 334); text: rail.tipOn?.tip ?? ""; font.pixelSize: 14 }
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: Cfg.s.rail === "left" || !rail.v ? rail.pad : 0
        anchors.rightMargin: Cfg.s.rail === "right" || !rail.v ? rail.pad : 0
        anchors.topMargin: Cfg.s.rail === "top" || rail.v ? rail.pad : 0
        anchors.bottomMargin: Cfg.s.rail === "bottom" || rail.v ? rail.pad : 0
        color: Cfg.bg
        radius: Cfg.s.railFloat ? Cfg.s.radius : 0
        border.width: Cfg.s.railFloat ? 1 : 0; border.color: Cfg.line
        Rectangle {
            visible: !Cfg.s.railFloat; color: Cfg.line
            width: rail.v ? 1 : parent.width; height: rail.v ? parent.height : 1
            x: Cfg.s.rail === "left" ? parent.width - 1 : 0; y: Cfg.s.rail === "top" ? parent.height - 1 : 0
        }

        GridLayout {
            anchors.fill: parent
            anchors.margins: 8
            flow: rail.v ? GridLayout.TopToBottom : GridLayout.LeftToRight
            rows: rail.v ? 99 : 1; columns: rail.v ? 1 : 99
            rowSpacing: 4; columnSpacing: 4

            Tap { Layout.alignment: Qt.AlignCenter; tip: "Search apps"; onClicked: Ui.toggle("launcher", rail.screen); Icon { anchors.centerIn: parent; name: "apps"; size: 26 } }

            // Workspaces: a long pill is where you are, a dot has windows.
            Grid {
                Layout.alignment: Qt.AlignCenter; Layout.margins: 8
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

            Repeater {
                model: rail.apps
                Tap {
                    id: app
                    required property var modelData
                    readonly property bool focused: modelData.wins.some(w => w.activated)
                    Layout.alignment: Qt.AlignCenter
                    tip: Apps.entry(modelData.id)?.name ?? modelData.id.replace(/-/g, " ").replace(/^./, c => c.toUpperCase())
                    active: focused
                    onClicked: m => {
                        const ws = modelData.wins;
                        if (!ws.length || m.button === Qt.MiddleButton) return Apps.entry(modelData.id)?.execute();
                        if (m.button === Qt.RightButton) return ws.forEach(w => w.close());
                        const i = ws.findIndex(w => w.activated);
                        ws[(i + 1) % ws.length].activate();
                    }
                    AppIcon { anchors.centerIn: parent; appId: app.modelData.id; size: 26 }
                    Rectangle {
                        visible: app.modelData.wins.length > 0
                        width: rail.v ? 3 : (app.focused ? 16 : 5); height: rail.v ? (app.focused ? 16 : 5) : 3; radius: 2
                        color: app.focused ? Cfg.accent : Cfg.dim
                        x: rail.v ? (Cfg.s.rail === "left" ? -6 : parent.width + 3) : (parent.width - width) / 2
                        y: rail.v ? (parent.height - height) / 2 : (Cfg.s.rail === "top" ? -6 : parent.height + 3)
                        Behavior on height { NumberAnimation { duration: Cfg.ms } }
                        Behavior on width { NumberAnimation { duration: Cfg.ms } }
                    }
                }
            }

            Item { Layout.fillHeight: true; Layout.fillWidth: true }

            Repeater {
                model: rail.main ? SystemTray.items : []
                Tap {
                    id: tray
                    required property var modelData
                    Layout.alignment: Qt.AlignCenter; implicitWidth: 32; implicitHeight: 30
                    tip: modelData.tooltipTitle || modelData.title
                    onClicked: m => {
                        if (m.button === Qt.LeftButton && !modelData.onlyMenu) return modelData.activate();
                        const p = tray.mapToItem(null, tray.width + 10, 0);
                        modelData.display(rail, p.x, p.y);
                    }
                    IconImage { anchors.centerIn: parent; implicitSize: 18; source: tray.modelData.icon }
                }
            }
            // Only while something runs: recording and the next timer.
            Tap {
                visible: rail.main && Rec.on; Layout.alignment: Qt.AlignCenter; implicitWidth: rail.v ? 40 : 66; tip: "Stop recording"; onClicked: Rec.toggle()
                Column { anchors.centerIn: parent; spacing: 4
                    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 10; height: 10; radius: 5; color: Cfg.accent }
                    Label { text: Rec.time; font.family: "Maerz Mono"; font.pixelSize: 12 } }
            }
            Tap {
                visible: rail.main && !!Timers.first; Layout.alignment: Qt.AlignCenter; implicitWidth: rail.v ? 40 : 66
                tip: Timers.first ? Timers.first.label + ", " + Timers.left(Timers.first) + " left" : ""; onClicked: Ui.toggle("panel", rail.screen)
                Column { anchors.centerIn: parent; spacing: 1
                    Icon { anchors.horizontalCenter: parent.horizontalCenter; name: "clock"; size: 18 }
                    Label { text: Timers.first ? Timers.left(Timers.first) : ""; font.family: "Maerz Mono"; font.pixelSize: 11 } }
            }
            Tap {
                visible: rail.main; Layout.alignment: Qt.AlignCenter; tip: "Talk to Claude, right click to type"; active: Claude.open
                onClicked: m => m.button === Qt.RightButton ? Claude.type() : Claude.open && Claude.s.state !== "listening" ? Claude.close() : Claude.talk()
                Icon { anchors.centerIn: parent; name: "wave"; size: 26 }
            }
            Tap {
                visible: rail.main; Layout.alignment: Qt.AlignCenter; tip: "Volume and more"; active: Ui.open === "panel"
                onClicked: m => m.button === Qt.RightButton ? Audio.toggleMute() : Ui.toggle("panel", rail.screen)
                wheels: true; onWheel: e => Audio.step(e.angleDelta.y > 0 ? 0.05 : -0.05)
                Icon { anchors.centerIn: parent; name: Audio.muted ? "mute" : "volume"; size: 24 }
                Rectangle { visible: Notes.unread > 0; width: 8; height: 8; radius: 4; color: Cfg.accent; anchors { top: parent.top; right: parent.right; margins: 5 } }
            }
            Tap {
                Layout.alignment: Qt.AlignCenter; Layout.topMargin: rail.v ? 4 : 0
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
    }
}
