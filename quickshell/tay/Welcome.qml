import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// The first start: language, keyboard, screens, bar and colours, one after the other. Settings, System opens it again.
LazyLoader {
    id: root
    active: Cfg.ready && !Cfg.s.welcomed
    property int step: 0
    onActiveChanged: step = 0
    readonly property var steps: [
        { title: "Hello", text: "Five short questions, then this is your desktop. Everything can be changed later in Settings." },
        { title: "Language", text: "For apps and messages, from the next login on. The desktop itself speaks English." },
        { title: "Keyboard", text: "Try it in the line below." },
        { title: "Screens", text: "Put them the way they stand on your desk." },
        { title: "Bar", text: "Where should it be? Settings, Bar can do more, also different on each screen." },
        { title: "Colours", text: "Every program follows along." },
        { title: "Ready", text: "These are worth knowing." } ]
    FloatingWindow {
        id: win
        title: "Welcome"
        color: Cfg.bg
        implicitWidth: 960; implicitHeight: 700; minimumSize: Qt.size(760, 560)
        onClosed: Cfg.set("welcomed", true)
        readonly property var now: root.steps[root.step]
        function next() { if (root.step < root.steps.length - 1) root.step++; else Cfg.set("welcomed", true); }
        Hills { anchors.fill: parent; visible: root.step === 0 || root.step === 6; alive: visible && Cfg.motion; opacity: 0.8 }
        Item {
            anchors { fill: parent; margins: 48 }
            focus: true
            Keys.onReturnPressed: win.next()
            Column {
                id: head
                width: parent.width; spacing: 14
                DotText { text: win.now.title; pitch: root.step === 0 ? 11 : 6; mark: Cfg.accent }
                Label { text: win.now.text; color: Cfg.dim; width: parent.width; wrapMode: Text.Wrap; elide: Text.ElideNone; font.pixelSize: 16 }
            }
            Flickable {
                anchors { top: head.bottom; topMargin: 28; left: parent.left; right: parent.right; bottom: feet.top; bottomMargin: 20 }
                clip: true; contentHeight: body.item?.implicitHeight ?? 0; boundsBehavior: Flickable.StopAtBounds
                Loader { id: body; width: parent.width; sourceComponent: [null, language, keyboard, screens, bar, look, keys][root.step] }
            }
            RowLayout {
                id: feet
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                Row { spacing: 8; Repeater { model: root.steps.length; Rectangle { required property int index; width: 9; height: 9; radius: 5; color: index === root.step ? Cfg.accent : index < root.step ? Cfg.dim : Cfg.knob } } }
                Item { Layout.fillWidth: true }
                Btn { visible: root.step === 0; text: "Skip"; onClicked: Cfg.set("welcomed", true) }
                Btn { visible: root.step > 0; text: "Back"; onClicked: root.step-- }
                Btn { strong: true; text: root.step === root.steps.length - 1 ? "Done" : root.step === 0 ? "Start" : "Next"; onClicked: win.next() }
            }
        }
        Component { id: language; ColumnLayout { id: langs; spacing: 12
            property string note: ""
            Process { id: change; property string to; command: ["sh", Quickshell.shellPath("language.sh"), to]; onExited: c => langs.note = c ? "Not changed" : "Set, from the next login on" }
            GridLayout { columns: 4; columnSpacing: 8; rowSpacing: 8; uniformCellWidths: true
                Repeater { model: [["en_US", "English"], ["de_DE", "Deutsch"], ["fr_FR", "Français"], ["es_ES", "Español"], ["it_IT", "Italiano"], ["pt_BR", "Português"], ["nl_NL", "Nederlands"], ["pl_PL", "Polski"], ["cs_CZ", "Čeština"], ["sv_SE", "Svenska"], ["da_DK", "Dansk"], ["tr_TR", "Türkçe"], ["uk_UA", "Українська"], ["ja_JP", "日本語"], ["ko_KR", "한국어"], ["zh_CN", "中文"]]
                    Tile { required property var modelData; text: modelData[1]; on: change.to ? change.to === modelData[0] : (Quickshell.env("LANG") ?? "").startsWith(modelData[0]); onClicked: { change.to = modelData[0]; change.running = true; } } } }
            Label { text: langs.note; color: Cfg.dim } } }
        Component { id: keyboard; ColumnLayout { spacing: 16
            GridLayout { columns: 4; columnSpacing: 8; rowSpacing: 8; uniformCellWidths: true
                Repeater { model: Cfg.keyboards; Tile { required property var modelData; text: modelData[1]; on: Cfg.s.kbLayout === modelData[0]; onClicked: Cfg.set("kbLayout", modelData[0]) } } }
            Field { Layout.fillWidth: true; hint: "Type here: y z ? - ä @" } } }
        Component { id: screens; PageScreens {} }
        Component { id: bar; GridLayout { columns: 4; columnSpacing: 8; uniformCellWidths: true
            Repeater { model: [["left", "Left"], ["right", "Right"], ["top", "Top"], ["bottom", "Bottom"]]
                Tile { id: side; required property var modelData; implicitHeight: 150; text: modelData[1]; on: Cfg.s.rail === modelData[0]; onClicked: { Cfg.set("rail", modelData[0]); Cfg.set("bars", "{}"); }
                    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 20; width: 130; height: 78; radius: 8; color: Cfg.bg; border.width: 1; border.color: Cfg.lift
                        readonly property string at: side.modelData[0]
                        Rectangle { color: Cfg.accent; radius: 3; readonly property bool tall: parent.at === "left" || parent.at === "right"
                            width: tall ? 9 : parent.width - 12; height: tall ? parent.height - 12 : 9; x: parent.at === "right" ? parent.width - 15 : 6; y: parent.at === "bottom" ? parent.height - 15 : 6 } } } } } }
        Component { id: look; ColumnLayout { spacing: 16
            GridLayout { columns: 3; columnSpacing: 8; uniformCellWidths: true
                Repeater { model: [["dark", "Dark"], ["light", "Light"], ["day", "By the time"]]; Tile { required property var modelData; text: modelData[1]; on: Cfg.s.theme === modelData[0]; onClicked: Cfg.set("theme", modelData[0]) } } }
            Row { spacing: 14; Repeater { model: ["#a978ff", "#6f8cff", "#3fb8c9", "#4cc38a", "#e0b13f", "#f0894a", "#f0718a", "#d66bff"]
                Rectangle { id: dot; required property string modelData; width: 40; height: 40; radius: 20; color: modelData
                    Rectangle { visible: Cfg.s.accent.toLowerCase() === dot.modelData; anchors.centerIn: parent; width: 14; height: 14; radius: 7; color: Cfg.bg }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Cfg.set("accent", dot.modelData) } } } } } }
        Component { id: keys; Rectangle { implicitHeight: list.height + 40; radius: Cfg.s.radius + 2; color: Cfg.raised
            Grid { id: list; x: 24; y: 20; columns: 2; columnSpacing: 28; rowSpacing: 12
                Repeater { model: ["Super", "Search and open apps", "Super Enter", "Terminal", "Super N", "Quick panel: sound, music, notifications", "Super ←→↑↓", "Move a window", "Super 1–9", "Go to a workspace", "Super Q", "Close a window", "Print", "Screenshot", "Super ,", "Settings", "Super F1", "All the other keys"]
                    Label { required property string modelData; required property int index; text: modelData; font.family: index % 2 ? "Maerz" : "Maerz Mono"; color: index % 2 ? Cfg.text : Cfg.accent } } } } }
    }
}
