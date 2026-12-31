import QtQuick
import QtQuick.Layouts

Overlay {
    id: root
    name: "keys"
    card.width: 800; card.height: grid.implicitHeight + 96
    card.x: (width - card.width) / 2; card.y: (height - card.height) / 2
    Label { x: 26; y: 20; text: "Shortcuts"; font.pixelSize: 21; font.weight: Font.DemiBold }
    GridLayout {
        id: grid
        x: 26; y: 66; width: parent.width - 52; columns: 4; rowSpacing: 11; columnSpacing: 14
        Repeater {
            model: [
                "Super", "Search apps", "Super ←→↑↓", "Move window",
                "Super Enter", "Terminal", "Super Alt ←→↑↓", "Focus window",
                "Super E", "Files", "Super Shift ←→", "Other screen",
                "Super B", "Firefox", "Super 1–9", "Go to workspace",
                "Ctrl Alt Space", "Claude app", "Super Shift 1–9", "Send to workspace",
                "Ctrl Shift Space", "Command Code", "Super M", "Swap with middle",
                "Super N", "Quick panel", "Super Space", "Float window",
                "Super V", "Clipboard history", "Super Ctrl ←→", "Next workspace",
                "Super Tab", "All workspaces", "Super Shift T", "Copy text on screen",
                "Super .", "Emoji", "Super Shift P", "Pick a colour",
                "Super G", "Game mode", "Super Shift R", "Record, again stops",
                "Super ,", "Settings", "Super F", "Fullscreen",
                "Print, Super Shift S", "Screenshot, draw, pin", "Super Q, Alt F4", "Close window",
                "Super ^", "Drop-down terminal", "Super L", "Lock",
                "Super Ctrl wheel", "Magnifier", "Alt Tab", "Switch windows",
                "Super C", "Talk to Claude", "Super Shift C", "Type to Claude",
                "Esc Esc", "Stop Claude", "Super + and −", "Brightness",
                "Super Ctrl 1–9", "Open a layout", "Super D, hold", "Dictation",
                "Super Shift G", "Games", "Super Shift F", "Focus"
            ]
            Label { required property string modelData; required property int index; text: modelData; font.family: index % 2 ? "Maerz" : "Maerz Mono"; font.pixelSize: index % 2 ? 15 : 14; color: index % 2 ? Cfg.text : Cfg.accent; Layout.fillWidth: index % 2 === 1 }
        }
    }
}
