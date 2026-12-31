import QtQuick
import QtQuick.Layouts
import Quickshell

// Where each screen's bar stands and what is on it.
ColumnLayout {
    id: root
    readonly property var names: Quickshell.screens.map(s => s.name).filter(n => n !== "Virtual-Echo")
    readonly property string at: names.includes(Ui.barScreen) ? Ui.barScreen : Ui.mainScreen.name
    readonly property var bar: Cfg.bar(at)
    readonly property var all: ({
        start: ["apps", "Search", "Apps, sums, timers"], spaces: ["screens", "Workspaces", ""], apps: ["files", "Apps", "Pinned and open ones"],
        gap: ["grip", "Gap", "Pushes what follows to the other end"], tray: ["chat", "Tray", "Small icons of running apps"], live: ["record", "Recording and timer", "Only while one runs"],
        claude: ["wave", "Claude", ""], volume: ["volume", "Volume and more", "Opens the quick panel"], clock: ["clock", "Clock", "Opens the calendar"], snip: ["scan", "Screenshot", ""], record: ["video", "Record", ""],
        windows: ["screens", "All workspaces", ""], clips: ["clipboard", "Clipboard", ""], game: ["game", "Game mode", ""], games: ["game", "Games", ""], settings: ["settings", "Settings", ""], lock: ["lock", "Lock", ""] })
    readonly property var used: bar.items.filter(i => all[i])
    readonly property var spare: Object.keys(all).filter(i => !used.includes(i))
    function put(items) { Cfg.setBar(at, { items: items }); }
    spacing: 24
    Component.onCompleted: { Monitors.refresh(); }

    // The desk: click an edge of a screen to put its bar there.
    Rectangle {
        Layout.fillWidth: true; implicitHeight: 210; radius: Cfg.s.radius + 2; color: Cfg.raised
        Row {
            anchors.centerIn: parent; spacing: 24
            Repeater {
                model: Quickshell.screens.filter(s => root.names.includes(s.name)).sort((a, b) => a.x - b.x)
                Column {
                    id: desk
                    required property var modelData
                    readonly property string name: modelData.name
                    readonly property bool sel: root.at === name
                    readonly property string side: Cfg.bar(name).side
                    spacing: 10
                    Rectangle {
                        id: glass
                        height: 130; width: Math.round(height * desk.modelData.width / desk.modelData.height); radius: 8; color: Cfg.bg
                        border.width: desk.sel ? 2 : 1; border.color: desk.sel ? Cfg.accent : Cfg.lift
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Ui.barScreen = desk.name }
                        Repeater {
                            model: ["left", "right", "top", "bottom"]
                            Rectangle {
                                id: edge
                                required property string modelData
                                readonly property bool tall: modelData === "left" || modelData === "right"
                                readonly property bool on: desk.side === modelData
                                width: tall ? 9 : parent.width - 36; height: tall ? parent.height - 36 : 9; radius: 4.5
                                x: modelData === "left" ? 8 : modelData === "right" ? parent.width - 17 : 18
                                y: modelData === "top" ? 8 : modelData === "bottom" ? parent.height - 17 : 18
                                color: on ? Cfg.accent : spot.containsMouse ? Cfg.knob : "transparent"
                                MouseArea { id: spot; anchors.fill: parent; anchors.margins: -7; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { Ui.barScreen = desk.name; Cfg.setBar(desk.name, { side: edge.modelData }); } }
                            }
                        }
                    }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: Monitors.get(desk.name)?.label ?? desk.name; color: desk.sel ? Cfg.text : Cfg.dim; font.pixelSize: 14; font.weight: desk.sel ? Font.DemiBold : Font.Normal }
                }
            }
        }
    }

    Group {
        Line { text: "Side"; Pick { value: root.bar.side; options: [["left", "Left"], ["right", "Right"], ["top", "Top"], ["bottom", "Bottom"], ["off", "Hidden"]]; onPicked: v => Cfg.setBar(root.at, { side: v }) } }
    }

    Group {
        title: "On this bar"
        note: "Drag to change the order. A right click on an empty spot of a bar brings you here."
        Item {
            id: list
            readonly property int row: 46
            Layout.fillWidth: true; implicitHeight: root.used.length * row
            Repeater {
                model: root.used
                Rectangle {
                    id: part
                    required property string modelData
                    required property int index
                    property real pull: 0
                    readonly property bool held: hand.pressed
                    width: list.width; height: list.row; y: index * list.row + pull; z: held ? 2 : 0
                    radius: Cfg.s.radius; color: held ? Cfg.line : "transparent"
                    Rectangle { visible: part.index > 0 && !part.held; x: 16; width: parent.width - 32; height: 1; color: Cfg.line }
                    MouseArea {
                        id: hand
                        property real from
                        anchors.fill: parent; cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor; preventStealing: true
                        onPressed: m => { from = mapToItem(list, m.x, m.y).y; }
                        onPositionChanged: m => { part.pull = Math.max(-part.index * list.row, Math.min((root.used.length - 1 - part.index) * list.row, mapToItem(list, m.x, m.y).y - from)); }
                        onReleased: { const to = part.index + Math.round(part.pull / list.row), next = root.used.filter(i => i !== part.modelData); part.pull = 0; if (to !== part.index) { next.splice(to, 0, part.modelData); root.put(next); } }
                    }
                    Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; name: "grip"; size: 20; stroke: Cfg.dim }
                    Icon { x: 42; anchors.verticalCenter: parent.verticalCenter; name: root.all[part.modelData][0]; size: 20; visible: part.modelData !== "gap" }
                    Label { id: what; x: 76; anchors.verticalCenter: parent.verticalCenter; text: root.all[part.modelData][1] }
                    Label { anchors { left: what.right; leftMargin: 10; verticalCenter: parent.verticalCenter } text: root.all[part.modelData][2]; color: Cfg.dim; font.pixelSize: 13 }
                    Switch { anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } on: true; tip: root.all[part.modelData][1]; onToggled: root.put(root.used.filter(i => i !== part.modelData)) }
                }
            }
        }
    }
    Group {
        visible: root.spare.length > 0; title: "Not on it"
        Repeater {
            model: root.spare
            Line { id: off; required property string modelData; text: root.all[modelData][1]; sub: root.all[modelData][2]; Switch { tip: off.text; onToggled: root.put([...root.used, off.modelData]) } }
        }
    }
    Group {
        title: "Every bar"
        Line { text: "Size"; Num { key: "railSize"; from: 48; to: 72; step: 2; unit: " px" } }
        Line { text: "Floating"; sub: "A gap around the bar"; Switch { key: "railFloat" } }
        Line { text: "Keys open menus on"; Pick { key: "menusHere"; options: [[true, "The screen in use"], [false, "The main screen"]] } }
        Line { text: "Copy this bar to every screen"; Btn { text: "Copy"; onClicked: root.names.forEach(n => Cfg.setBar(n, { side: root.bar.side, items: root.used })) } }
        Line { text: "Start over"; Btn { text: "Reset the bars"; onClicked: Cfg.set("bars", "{}") } }
    }
}
