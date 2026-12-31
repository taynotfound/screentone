import QtQuick
import QtQuick.Layouts
import Quickshell

GridLayout {
    columns: 2; rowSpacing: 14; columnSpacing: 10
            Name { text: "Accent" }
            Row {
                spacing: 10
                Repeater {
                    model: ["#a978ff", "#8a5cf0", "#7b3ce6", "#b98cff", "#c792ea", "#d66bff", "#8f8cff"]
                    Rectangle {
                        required property string modelData
                        width: 32; height: 32; radius: 16; color: modelData; border.width: Cfg.s.accent.toLowerCase() === modelData ? 3 : 0; border.color: Cfg.text
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Cfg.set("accent", parent.modelData) }
                    }
                }
                Rectangle {
                    width: 96; height: 32; radius: Math.min(16, Cfg.s.radius); color: Cfg.raised; border.width: 1; border.color: hex.activeFocus ? Cfg.accent : Cfg.line
                    TextInput { id: hex; anchors.fill: parent; anchors.leftMargin: 12; verticalAlignment: Text.AlignVCenter; text: Cfg.s.accent; color: Cfg.text; font.family: "Maerz Mono"; font.pixelSize: 14
                        validator: RegularExpressionValidator { regularExpression: /#[0-9a-fA-F]{6}/ } onAccepted: Cfg.set("accent", text) }
                }
            }
            Name { text: "Rail" }
            Column { spacing: 8
                Pick { key: "rail"; options: [["left", "Left"], ["right", "Right"], ["top", "Top"], ["bottom", "Bottom"]] }
                Pick { key: "railFloat"; options: [[false, "On the edge"], [true, "Floating"]] } }
            Name { text: "Rail size" } Num { key: "railSize"; from: 48; to: 72; step: 2; unit: " px" }
            Name { text: "Corners" } Num { key: "radius"; from: 0; to: 24; unit: " px" }
            Name { text: "Window gap" } Num { key: "gap"; from: 0; to: 32; step: 2; unit: " px" }
            Name { text: "Border" } Num { key: "border"; from: 0; to: 6; unit: " px" }
            Name { text: "Wallpaper" }
            Column { spacing: 8
                Pick { key: "wall"; options: [["hills", "Dot hills"], ["grid", "Dot grid"], ["plain", "Plain"], ["image", "Picture"]] }
                Rectangle {
                    visible: Cfg.s.wall === "image"; width: 400; height: 34; radius: Math.min(17, Cfg.s.radius); color: Cfg.raised; border.width: 1; border.color: path.activeFocus ? Cfg.accent : Cfg.line
                    TextInput { id: path; anchors.fill: parent; anchors.margins: 10; verticalAlignment: Text.AlignVCenter; clip: true; text: Cfg.s.wallImage; color: Cfg.text; font.family: "Maerz Mono"; font.pixelSize: 13; onEditingFinished: Cfg.set("wallImage", text) }
                    Label { visible: !path.text; x: 12; anchors.verticalCenter: parent.verticalCenter; text: "Path to a picture, then Enter"; color: Cfg.dim; font.pixelSize: 13 }
                } }
            Name { text: "Dots move" } Pick { key: "wallMotion"; options: [["calm", "Calm"], ["lively", "Lively"], ["off", "Still"]] }
            Name { text: "Dot size" } Num { key: "wallDots"; from: 50; to: 150; step: 5; unit: " %" }
            Name { text: "Clock" }
            Column { spacing: 8
                Pick { key: "clock"; options: [["dots", "Dots"], ["plain", "Plain"], ["off", "Off"]] }
                Pick { key: "clockDate"; options: [[true, "With date"], [false, "Time only"]] } }
            Name { text: "Clock place" }
            Grid { columns: 3; spacing: 4
                Repeater { model: ["top-left", "top", "top-right", "left", "center", "right", "bottom-left", "bottom", "bottom-right"]
                    Tap { required property string modelData; tip: modelData; implicitWidth: 34; implicitHeight: 24; color: Cfg.s.clockPlace === modelData ? Cfg.accent : hovered ? Cfg.line : Cfg.raised; onClicked: Cfg.set("clockPlace", modelData) } } }
            Name { text: "Clock size" } Num { key: "clockSize"; from: 5; to: 22 }
            Name { text: "Motion" } Pick { key: "motion"; options: [[true, "Animated"], [false, "Off"]] }
            Name { text: "Notifications" } Pick { key: "quiet"; options: [[false, "Show"], [true, "Quiet"]] }
            Name { text: "" } Btn { text: "Reset the look"; onClicked: Cfg.reset() }
}
