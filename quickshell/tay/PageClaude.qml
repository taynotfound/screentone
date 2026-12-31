import QtQuick
import QtQuick.Layouts

ColumnLayout {
    spacing: 24
    Group {
        Line { text: "May use the mouse"; Pick { key: "claudeAsk"; options: [["once", "Ask per request"], ["each", "Ask each step"], ["guide", "Only point"]] } }
        Line { text: "Model"; Pick { key: "claudeModel"; options: [["haiku", "Fastest"], ["sonnet", "Balanced"], ["opus", "Smartest"]] } }
    }
    Group {
        title: "Voice"
        Line { text: "Speaks"; Pick { key: "claudeSpeak"; options: [["voice", "When I talk"], ["always", "Always"], ["never", "Never"]] } }
        Line { text: "Keep listening after an answer"; Switch { key: "claudeFollow" } }
        Line { text: "Voice"; Drop { value: Cfg.s.claudeVoice; options: [...Array(10).keys()].map(i => [i, "Voice " + (i + 1)]); onPicked: v => { Cfg.set("claudeVoice", v); Claude.send({ do: "try", text: "Hi, this is how I sound." }); } } }
        Line { text: "Speed"; Num { key: "claudeSpeed"; from: 80; to: 160; step: 5; unit: " %" } }
    }
}
