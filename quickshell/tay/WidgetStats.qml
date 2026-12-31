import QtQuick

Widget {
    id: root
    property bool counted: false
    function count() { if (seen !== counted) { counted = seen; Stats.watchers += seen ? 1 : -1; } }
    onSeenChanged: count()
    Component.onDestruction: if (counted) Stats.watchers--
    Column {
        spacing: 12
        Repeater {
            model: [["Processor", Stats.cpu], ["Memory", Stats.mem], ...(Stats.gpu >= 0 ? [["Graphics", Stats.gpu]] : [])]
            Item {
                id: row
                required property var modelData
                width: 260; height: 34
                Label { text: row.modelData[0]; font.pixelSize: 14; color: Cfg.dim }
                Label { anchors.right: parent.right; text: (row.modelData[0] === "Processor" && Stats.temp ? Stats.temp + "°   " : "") + row.modelData[1] + "%"; font.family: "Maerz Mono"; font.pixelSize: 14 }
                DotBar { y: 26; width: 260; value: row.modelData[1] / 100 }
            }
        }
    }
}
