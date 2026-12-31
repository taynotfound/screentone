import QtQuick
import QtQuick.Layouts
import Quickshell

GridLayout {
    id: root
    readonly property var m: Monitors.get(Monitors.picked)
    readonly property string res: m?.mode.split("@")[0] ?? ""
    columns: 2; rowSpacing: 14; columnSpacing: 10
    Component.onCompleted: { Monitors.refresh(); Screens.refresh(); }

    Hint { text: "Drag the monitors to where they stand on your desk. Edges and centres snap." }
    Rectangle {
        id: map
        Layout.columnSpan: 2; Layout.fillWidth: true; implicitHeight: 260; color: Cfg.raised; radius: Cfg.s.radius; clip: true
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
        Layout.columnSpan: 2; Layout.fillWidth: true; spacing: 8
        Btn { text: Ui.guides ? "Hide lines" : "Show lines on the screens"; onClicked: Ui.guides = !Ui.guides }
        Item { Layout.fillWidth: true }
        Label { visible: Monitors.trying; text: "Going back in " + Monitors.left + " s"; color: Cfg.dim }
        Btn { visible: Monitors.trying; text: "Undo"; onClicked: Monitors.undo() }
        Btn { visible: Monitors.trying; strong: true; text: "Keep"; onClicked: Monitors.keep() }
        Btn { visible: !Monitors.trying && Monitors.dirty; text: "Discard"; onClicked: Monitors.list = Monitors.live }
        Btn { visible: !Monitors.trying; enabled: Monitors.dirty; strong: Monitors.dirty; text: "Apply"; onClicked: Monitors.apply() }
    }
    Hint { visible: Ui.guides; text: "The purple lines should continue from one screen to the next. Use the arrows below until they do. Screens with different pixel sizes can only match exactly at one height." }

    Head { text: root.m?.label ?? "" }
    Name { text: "Use it" }
    Pick { enabled: !Monitors.trying; value: root.m?.on; options: [[true, "On"], [false, "Off"]]
        onPicked: v => { if (v || Monitors.on.length > 1) Monitors.edit(root.m.name, { on: v }); } }
    Name { text: "Main screen"; visible: !!root.m?.on }
    Pick { visible: !!root.m?.on; value: Ui.mainScreen.name === root.m?.name; options: [[true, "Menus and clock here"]]; onPicked: Cfg.set("mainScreen", root.m.name) }
    Name { text: "Fine position"; visible: !!root.m?.on }
    Row {
        visible: !!root.m?.on; spacing: 4; enabled: !Monitors.trying
        Repeater {
            model: [["← 10", -10, 0], ["←", -1, 0], ["→", 1, 0], ["→ 10", 10, 0], ["↑ 10", 0, -10], ["↑", 0, -1], ["↓", 0, 1], ["↓ 10", 0, 10]]
            Btn { required property var modelData; text: modelData[0]; onClicked: Monitors.place(root.m.name, root.m.x + modelData[1], root.m.y + modelData[2], false) }
        }
    }
    Name { text: "Resolution"; visible: !!root.m?.on }
    Pick { visible: !!root.m?.on; enabled: !Monitors.trying; value: root.res; options: [...new Set((root.m?.modes ?? []).map(x => x.split("@")[0]))].slice(0, 9).map(r => [r, r.replace("x", " × ")])
        onPicked: v => Monitors.edit(root.m.name, { mode: root.m.modes.filter(x => x.startsWith(v + "@")).sort((a, b) => b.split("@")[1] - a.split("@")[1])[0], scale: 1 }) }
    Name { text: "Refresh rate"; visible: !!root.m?.on }
    Pick { visible: !!root.m?.on; enabled: !Monitors.trying; value: root.m?.mode; options: (root.m?.modes ?? []).filter(x => x.startsWith(root.res + "@")).map(x => [x, Math.round(x.split("@")[1]) + " Hz"])
        onPicked: v => Monitors.edit(root.m.name, { mode: v }) }
    Name { text: "Size of things"; visible: !!root.m?.on }
    Pick { visible: !!root.m?.on; enabled: !Monitors.trying; value: root.m?.scale
        options: [1, 1.25, 1.5, 2].filter(s => root.res.split("x").every(n => Number.isInteger(n / s))).map(s => [s, s * 100 + " %"])
        onPicked: v => Monitors.edit(root.m.name, { scale: v }) }
    Name { text: "Rotation"; visible: !!root.m?.on }
    Pick { visible: !!root.m?.on; enabled: !Monitors.trying; value: root.m?.transform; options: [[0, "Normal"], [1, "90°"], [2, "180°"], [3, "270°"]]; onPicked: v => Monitors.edit(root.m.name, { transform: v }) }

    Head { text: "Light" }
    Repeater {
        model: Screens.list.length
        RowLayout {
            id: lamp
            required property int index
            readonly property var mon: Screens.list[index]
            Layout.columnSpan: 2; spacing: 10
            Name { text: lamp.mon?.name ?? ""; topPadding: 0; Layout.alignment: Qt.AlignVCenter }
            Slide { Layout.preferredWidth: 330; wheels: false; label: "Brightness"; value: lamp.mon?.level ?? 0; onMoved: v => Screens.set(lamp.mon.bus, v) }
            Label { text: Math.round((lamp.mon?.level ?? 0) * 100) + " %"; font.family: "Maerz Mono"; font.pixelSize: 14 }
        }
    }
    Name { text: "Night light" } Pick { key: "night"; options: [[true, "On"], [false, "Off"]] }
    Name { text: "Warmth" } Num { key: "nightTemp"; from: 1000; to: 6500; step: 100; unit: " K" }
}
