import QtQuick

Widget {
    id: root
    Item {
        width: 260; height: Weather.now ? 142 : 40
        Label { anchors.verticalCenter: parent.verticalCenter; visible: !Weather.now; width: 260; color: Cfg.dim; font.pixelSize: 14; text: Weather.place ? "Waiting for the weather" : "Set your place in Settings, Widgets" }
        Item {
            visible: !!Weather.now; anchors.fill: parent
            DotText { pitch: 6; text: (Weather.now?.temp ?? 0) + "°" }
            Icon { x: 212; y: -4; size: 48; name: Weather.now?.icon ?? "" }
            Label { y: 52; width: 260; color: Cfg.dim; font.pixelSize: 14; text: (Weather.now?.word ?? "") + " in " + (Weather.place?.name ?? "") }
            Row {
                y: 84
                Repeater {
                    model: Weather.days
                    Column {
                        id: day
                        required property var modelData
                        width: 65; spacing: 3
                        Label { text: day.modelData.name; color: Cfg.dim; font.pixelSize: 12 }
                        Icon { name: day.modelData.icon; size: 20 }
                        Label { text: day.modelData.high + "° " + day.modelData.low + "°"; font.pixelSize: 13 }
                    }
                }
            }
        }
    }
}
