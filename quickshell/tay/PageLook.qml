import QtQuick
import QtQuick.Layouts

ColumnLayout {
    spacing: 24
    Group {
        Line {
            text: "Accent"
            Repeater {
                model: ["#a978ff", "#8a5cf0", "#7b3ce6", "#b98cff", "#c792ea", "#d66bff", "#8f8cff"]
                Rectangle {
                    id: dot
                    required property string modelData
                    readonly property bool on: Cfg.s.accent.toLowerCase() === modelData
                    implicitWidth: 24; implicitHeight: 24; radius: 12; color: modelData
                    Rectangle { visible: dot.on; anchors.centerIn: parent; width: 8; height: 8; radius: 4; color: Cfg.bg }
                    MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: Cfg.set("accent", dot.modelData) }
                }
            }
            Rectangle {
                implicitWidth: 92; implicitHeight: 34; radius: Math.min(17, Cfg.s.radius); color: Cfg.bg; border.width: hex.activeFocus ? 1 : 0; border.color: Cfg.accent
                TextInput { id: hex; anchors.fill: parent; anchors.leftMargin: 12; verticalAlignment: Text.AlignVCenter; text: Cfg.s.accent; color: Cfg.text; font.family: "Maerz Mono"; font.pixelSize: 13
                    validator: RegularExpressionValidator { regularExpression: /#[0-9a-fA-F]{6}/ } onAccepted: Cfg.set("accent", text) }
            }
        }
        Line { text: "Animations"; sub: "Off in game mode anyway"; Switch { key: "motion" } }
    }
    Group {
        title: "Windows"
        Line { text: "Round corners"; Num { key: "radius"; from: 0; to: 24; unit: " px" } }
        Line { text: "Gap"; Num { key: "gap"; from: 0; to: 32; step: 2; unit: " px" } }
        Line { text: "Border"; Num { key: "border"; from: 0; to: 6; unit: " px" } }
    }
    Group {
        title: "Wallpaper"
        Line { text: "Style"; Pick { key: "wall"; options: [["hills", "Dot hills"], ["grid", "Dot grid"], ["plain", "Plain"], ["image", "Picture"]] } }
        Line {
            visible: Cfg.s.wall === "image"; text: "Picture"
            Rectangle {
                implicitWidth: 360; implicitHeight: 34; radius: Math.min(17, Cfg.s.radius); color: Cfg.bg; border.width: path.activeFocus ? 1 : 0; border.color: Cfg.accent
                TextInput { id: path; anchors.fill: parent; anchors.margins: 10; verticalAlignment: Text.AlignVCenter; clip: true; text: Cfg.s.wallImage; color: Cfg.text; font.family: "Maerz Mono"; font.pixelSize: 13; onEditingFinished: Cfg.set("wallImage", text) }
                Label { visible: !path.text; x: 12; anchors.verticalCenter: parent.verticalCenter; text: "Path to a picture, then Enter"; color: Cfg.dim; font.pixelSize: 13 }
            }
        }
        Line { visible: ["hills", "grid"].includes(Cfg.s.wall); text: "Movement"; Pick { key: "wallMotion"; options: [["calm", "Calm"], ["lively", "Lively"], ["off", "Still"]] } }
        Line { visible: ["hills", "grid"].includes(Cfg.s.wall); text: "Dot size"; Num { key: "wallDots"; from: 50; to: 150; step: 5; unit: " %" } }
    }
    Group {
        title: "Desktop clock"
        Line { text: "Style"; Pick { key: "clock"; options: [["dots", "Dots"], ["plain", "Plain"], ["off", "Off"]] } }
        Line { visible: Cfg.s.clock !== "off"; text: "Date"; Switch { key: "clockDate" } }
        Line { visible: Cfg.s.clock !== "off"; text: "Size"; Num { key: "clockSize"; from: 5; to: 22 } }
        Line {
            visible: Cfg.s.clock !== "off"; text: "Place"
            Grid { columns: 3; spacing: 4
                Repeater { model: ["top-left", "top", "top-right", "left", "center", "right", "bottom-left", "bottom", "bottom-right"]
                    Tap { required property string modelData; tip: modelData; implicitWidth: 34; implicitHeight: 22; radius: 6; color: Cfg.s.clockPlace === modelData ? Cfg.accent : hovered ? Cfg.line : Cfg.bg; onClicked: Cfg.set("clockPlace", modelData) } } }
        }
    }
    Group { Line { text: "Start over"; sub: "Colours, bars, wallpaper and clock"; Btn { text: "Reset the look"; onClicked: Cfg.reset() } } }
}
