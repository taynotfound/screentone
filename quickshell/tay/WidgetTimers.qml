import QtQuick

Widget {
    id: root
    Column {
        spacing: 12
        Label { visible: !Timers.list.length; text: "Timer"; color: Cfg.dim; font.pixelSize: 14 }
        Repeater {
            model: Timers.list
            Item {
                id: row
                required property var modelData
                width: 230; height: 50
                Label { width: 190; text: row.modelData.label; color: Cfg.dim; font.pixelSize: 14 }
                DotText { y: 24; pitch: 3.6; text: Timers.left(row.modelData); mark: Cfg.accent }
                BarTool { anchors { right: parent.right; bottom: parent.bottom } width: 32; height: 32; icon: "close"; tip: "Cancel " + row.modelData.label; onClicked: Timers.drop(row.modelData) }
            }
        }
        Row {
            spacing: 6
            Repeater { model: [5, 10, 25, 60]; Btn { required property int modelData; width: 53; text: modelData + " m"; tip: modelData + " minutes"; onClicked: Timers.add(modelData * 60, modelData + " minutes") } }
        }
    }
}
