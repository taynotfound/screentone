import QtQuick
import QtQuick.Layouts
import Quickshell

// The settings app: a normal window with a list of pages.
LazyLoader {
    id: root
    active: Ui.page !== ""
    readonly property var pages: [
        ["screens", "Screens", "screens"], ["sound", "Sound", "volume"], ["notes", "Notifications", "bell"], ["bar", "Bar", "bar"], ["look", "Look", "look"], ["widgets", "Widgets", "widget"], ["layouts", "Layouts", "layout"], ["input", "Mouse and keys", "keyboard"], ["access", "Easier to use", "access"],
        ["bluetooth", "Bluetooth", "bluetooth"], ["network", "Network", "server"], ["apps", "Default apps", "apps"], ["claude", "Claude", "claude"], ["undo", "Undo", "back"], ["move", "New PC", "case"], ["system", "System", "settings"]]
    FloatingWindow {
        id: win
        title: "Settings"
        color: Cfg.bg
        implicitWidth: 960; implicitHeight: 700; minimumSize: Qt.size(760, 480)
        onClosed: Ui.page = ""
        Item {
            anchors.fill: parent; focus: true
            Keys.onEscapePressed: Ui.page = ""
                        Column {
                x: 12; y: 16; width: 188; spacing: 2
                Repeater {
                    model: root.pages
                    Tap {
                        id: it
                        required property var modelData
                        readonly property bool on: Ui.page === modelData[0]
                        width: 188; height: 38; tip: modelData[1]; active: on
                        onClicked: Ui.page = modelData[0]
                        Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; name: it.modelData[2]; size: 22 }
                        Label { x: 42; width: 142; anchors.verticalCenter: parent.verticalCenter; text: it.modelData[1]; color: it.on ? Cfg.text : Cfg.dim; font.weight: it.on ? Font.DemiBold : Font.Normal }
                    }
                }
            }
            Label { x: 232; y: 22; text: root.pages.find(p => p[0] === Ui.page)?.[1] ?? ""; font.pixelSize: 24; font.weight: Font.DemiBold }
            Flickable {
                x: 232; y: 70; width: parent.width - 244; height: parent.height - 70; clip: true; boundsBehavior: Flickable.StopAtBounds
                contentHeight: page.height + 28
                Loader {
                    id: page
                    width: parent.width - 12
                    source: { const p = root.pages.find(p => p[0] === Ui.page); return p ? "Page" + p[0].replace(/^./, c => c.toUpperCase()) + ".qml" : ""; }
                }
            }
        }
    }
}
