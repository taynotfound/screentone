import QtQuick
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    id: root
    readonly property var m: Monitors.get(Monitors.picked)
    readonly property string res: m?.mode.split("@")[0] ?? ""
    spacing: 24
    Component.onCompleted: { Monitors.refresh(); Screens.refresh(); }

    Rectangle {
        id: map
        Layout.fillWidth: true; implicitHeight: 260; color: Cfg.raised; radius: Cfg.s.radius + 2; clip: true
        readonly property var ext: Monitors.on.reduce((a, m) => { const [w, h] = Monitors.size(m); return [Math.max(a[0], m.x + w), Math.max(a[1], m.y + h)]; }, [1, 1])
        readonly property real k: Math.min((width - 120) / ext[0], (height - 70) / ext[1])
        Repeater {
            model: Monitors.on
            Rectangle {
                id: box
                required property var modelData
                readonly property bool sel: modelData.name === Monitors.picked
                property real dx: 0
                property real dy: 0
                z: sel ? 2 : 1
                x: (map.width - map.ext[0] * map.k) / 2 + modelData.x * map.k + dx; y: (map.height - map.ext[1] * map.k) / 2 + modelData.y * map.k + dy
                width: Monitors.size(modelData)[0] * map.k; height: Monitors.size(modelData)[1] * map.k
                color: Cfg.bg; radius: 6; border.width: sel ? 3 : 1; border.color: sel ? Cfg.accent : Cfg.dim
                Column {
                    anchors.centerIn: parent; spacing: 3
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: box.modelData.label; font.weight: Font.DemiBold; width: Math.min(implicitWidth, box.width - 12) }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: box.modelData.x + ", " + box.modelData.y; color: Cfg.dim; font.family: "Maerz Mono"; font.pixelSize: 13 }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; visible: Ui.mainScreen.name === box.modelData.name; text: "Main"; color: Cfg.accent; font.pixelSize: 13 }
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.SizeAllCursor; preventStealing: true; enabled: !Monitors.trying
                    property point from
                    onPressed: e => { from = mapToItem(map, e.x, e.y); }
                    onPositionChanged: e => { const p = mapToItem(map, e.x, e.y); box.dx = p.x - from.x; box.dy = p.y - from.y; }
                    onReleased: {
                        const moved = Math.hypot(box.dx, box.dy) > 4, name = box.modelData.name, x = box.modelData.x + box.dx / map.k, y = box.modelData.y + box.dy / map.k;
                        box.dx = box.dy = 0; Monitors.picked = name;
                        if (moved) Monitors.place(name, x, y, true);
                    }
                }
            }
        }
    }
    RowLayout {
        Layout.fillWidth: true; spacing: 8
        Btn { text: Ui.guides ? "Hide lines" : "Show lines"; onClicked: Ui.guides = !Ui.guides }
        Label { Layout.fillWidth: true; text: Ui.guides ? "The purple lines should continue from one screen to the next." : "Drag the screens to where they stand."; color: Cfg.dim; font.pixelSize: 13 }
        Label { visible: Monitors.trying; text: "Going back in " + Monitors.left + " s"; color: Cfg.dim }
        Btn { visible: Monitors.trying; text: "Undo"; onClicked: Monitors.undo() }
        Btn { visible: Monitors.trying; strong: true; text: "Keep"; onClicked: Monitors.keep() }
        Btn { visible: !Monitors.trying && Monitors.dirty; text: "Discard"; onClicked: Monitors.list = Monitors.live }
        Btn { visible: !Monitors.trying; enabled: Monitors.dirty; strong: Monitors.dirty; text: "Apply"; onClicked: Monitors.apply() }
    }

    Group {
        title: root.m?.label ?? ""
        enabled: !Monitors.trying
        Line { text: "Use it"; Switch { tip: "Use this screen"; on: root.m?.on ?? false; onToggled: v => { if (v || Monitors.on.length > 1) Monitors.edit(root.m.name, { on: v }); } } }
        Line { visible: !!root.m?.on; text: "Main screen"; sub: "Desktop clock and notifications"; Switch { tip: "Main screen"; on: Ui.mainScreen.name === root.m?.name; onToggled: v => { if (v) Cfg.set("mainScreen", root.m.name); } } }
        Line { visible: !!root.m?.on; text: "Resolution"; Drop { value: root.res; options: [...new Set((root.m?.modes ?? []).map(x => x.split("@")[0]))].map(r => [r, r.replace("x", " × ")])
            onPicked: v => Monitors.edit(root.m.name, { mode: root.m.modes.filter(x => x.startsWith(v + "@")).sort((a, b) => b.split("@")[1] - a.split("@")[1])[0], scale: 1 }) } }
        Line { visible: !!root.m?.on; text: "Refresh rate"; Drop { value: root.m?.mode; options: (root.m?.modes ?? []).filter(x => x.startsWith(root.res + "@")).map(x => [x, Math.round(x.split("@")[1]) + " Hz"])
            onPicked: v => Monitors.edit(root.m.name, { mode: v }) } }
        Line { visible: !!root.m?.on; text: "Size of things"; Pick { value: root.m?.scale; options: [1, 1.25, 1.5, 2].filter(s => root.res.split("x").every(n => Number.isInteger(n / s))).map(s => [s, s * 100 + " %"])
            onPicked: v => Monitors.edit(root.m.name, { scale: v }) } }
        Line { visible: !!root.m?.on; text: "Rotation"; Pick { value: root.m?.transform; options: [[0, "None"], [1, "90°"], [2, "180°"], [3, "270°"]]; onPicked: v => Monitors.edit(root.m.name, { transform: v }) } }
        Line {
            visible: !!root.m?.on && Ui.guides; text: "Fine position"
            Repeater {
                model: [["← 10", -10, 0], ["←", -1, 0], ["→", 1, 0], ["→ 10", 10, 0], ["↑ 10", 0, -10], ["↑", 0, -1], ["↓", 0, 1], ["↓ 10", 0, 10]]
                Btn { required property var modelData; implicitWidth: modelData[0].length > 1 ? 52 : 34; color: hovered ? Cfg.line : Cfg.bg; text: modelData[0]; onClicked: Monitors.place(root.m.name, root.m.x + modelData[1], root.m.y + modelData[2], false) }
            }
        }
    }
    Group {
        title: "Light"
        Repeater {
            model: Screens.list.length
            Line { id: lamp; required property int index; readonly property var mon: Screens.list[index]; text: mon?.name ?? ""
                Num { from: 0; to: 100; step: 5; unit: " %"; label: "Brightness"; value: (lamp.mon?.level ?? 0) * 100; onMoved: v => Screens.set(lamp.mon.bus, v / 100) } }
        }
        Line { text: "Night light"; Switch { key: "night" } }
        Line { visible: Cfg.s.night; text: "Warmth"; Num { key: "nightTemp"; from: 1000; to: 6500; step: 100; unit: " K" } }
    }
}
