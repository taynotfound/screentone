import QtQuick
import QtQuick.Layouts
import Quickshell

GridLayout {
    columns: 2; rowSpacing: 14; columnSpacing: 10
            Name { text: "May use mouse" } Pick { key: "claudeAsk"; options: [["once", "Ask per request"], ["each", "Ask each step"], ["guide", "Only point"]] }
            Name { text: "Speaks" }
            Column { spacing: 8
                Pick { key: "claudeSpeak"; options: [["voice", "When I talk"], ["always", "Always"], ["never", "Never"]] }
                Pick { key: "claudeFollow"; options: [[true, "Keep listening after"], [false, "One question"]] } }
            Name { text: "Voice" }
            Row { spacing: 4
                Repeater { model: 10
                    Tap { required property int index; readonly property bool on: Cfg.s.claudeVoice === index; tip: "Voice " + (index + 1); implicitWidth: 36; implicitHeight: 34; color: on ? Cfg.accent : hovered ? Cfg.line : Cfg.raised
                        onClicked: { Cfg.set("claudeVoice", index); Claude.send({ do: "try", text: "Hi, this is how I sound." }); }
                        Label { anchors.centerIn: parent; text: index + 1; font.pixelSize: 14; color: parent.parent.on ? Cfg.bg : Cfg.text } } } }
            Name { text: "Voice speed" } Num { key: "claudeSpeed"; from: 80; to: 160; step: 5; unit: " %" }
            Name { text: "Model" } Pick { key: "claudeModel"; options: [["haiku", "Fastest"], ["sonnet", "Balanced"], ["opus", "Smartest"]] }
}
