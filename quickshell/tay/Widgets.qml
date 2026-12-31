import QtQuick
import Quickshell

// The widgets of one screen, on top of its wallpaper.
Item {
    id: root
    property var wall
    readonly property var kinds: ({ music: "WidgetMusic.qml", weather: "WidgetWeather.qml", timers: "WidgetTimers.qml", stats: "WidgetStats.qml" })
    Repeater {
        model: Object.keys(root.kinds)
        Loader {
            required property string modelData
            readonly property var spot: Cfg.widget(modelData)
            // On its screen, or on the main one while that screen is away.
            active: !!spot && (spot.screen === root.wall.screen.name || root.wall.screen === Ui.mainScreen && !Quickshell.screens.some(s => s.name === spot.screen))
            onActiveChanged: load()
            Component.onCompleted: load()
            function load() { if (active) setSource(root.kinds[modelData], { kind: modelData, wall: root.wall }); }
        }
    }
}
