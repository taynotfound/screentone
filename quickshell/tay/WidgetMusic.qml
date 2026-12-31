import QtQuick
import Quickshell.Services.Mpris
import Quickshell.Widgets

Widget {
    id: root
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    Timer { running: root.seen && !!root.player?.isPlaying; repeat: true; interval: 1000; onTriggered: root.player.positionChanged() }
    Item {
        width: 316; height: 96
        ClippingRectangle { width: 96; height: 96; radius: Cfg.s.radius; color: Cfg.raised
            Icon { anchors.centerIn: parent; name: "music"; size: 40 }
            Image { anchors.fill: parent; source: root.player?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop; asynchronous: true } }
        Label { x: 112; y: 0; width: 204; text: root.player?.trackTitle || "Nothing playing"; font.weight: Font.DemiBold; font.pixelSize: 16 }
        Label { x: 112; y: 22; width: 204; text: root.player?.trackArtist ?? ""; color: Cfg.dim; font.pixelSize: 14 }
        Row { x: 104; y: 40; visible: !!root.player
            BarTool { width: 36; height: 36; icon: "prev"; tip: "Previous"; onClicked: root.player.previous() }
            BarTool { width: 36; height: 36; icon: root.player?.isPlaying ? "pause" : "play"; tip: "Play or pause"; onClicked: root.player.togglePlaying() }
            BarTool { width: 36; height: 36; icon: "next"; tip: "Next"; onClicked: root.player.next() } }
        DotBar { x: 112; y: 84; width: 204; visible: (root.player?.length ?? 0) > 0; value: root.player?.length > 0 ? root.player.position / root.player.length : 0 }
    }
}
