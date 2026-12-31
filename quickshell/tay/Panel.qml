import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Widgets

// Quick panel: sound, music, switches, notifications, power.
Overlay {
    id: root
    name: "panel"
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    readonly property string rail: Cfg.bar(screen?.name).side
    property string sure: ""   // power button that was clicked once
    onShownChanged: sure = ""
    Timer { id: unsure; interval: 4000; onTriggered: root.sure = "" }
    card.width: 380
    card.height: Math.min(col.implicitHeight + 32, height - 20)
    card.x: rail === "left" ? 10 : width - card.width - 10
    card.y: rail === "top" ? 10 : height - card.height - 10

    ColumnLayout {
        id: col
        x: 16; y: 16; width: parent.width - 32; spacing: 14

        RowLayout {
            Tap { tip: "Mute"; onClicked: Audio.toggleMute(); Icon { anchors.centerIn: parent; name: Audio.muted ? "mute" : "volume" } }
            Slide { Layout.fillWidth: true; label: "Volume"; value: Audio.level; fill: Audio.muted ? Cfg.dim : Cfg.accent; onMoved: v => Audio.set(v) }
            Label { text: Math.round(Audio.level * 100); font.family: "Maerz Mono"; Layout.preferredWidth: 30; horizontalAlignment: Text.AlignRight }
        }

        Repeater {
            model: Screens.list.length
            RowLayout {
                id: lamp
                required property int index
                readonly property var mon: Screens.list[index]
                Layout.fillWidth: true
                Item { implicitWidth: 40; implicitHeight: 40; Icon { anchors.centerIn: parent; name: "sun" } }
                ColumnLayout { spacing: 0
                    Label { visible: Screens.list.length > 1; text: lamp.mon?.name ?? ""; color: Cfg.dim; font.pixelSize: 12 }
                    Slide { Layout.fillWidth: true; label: "Brightness " + (lamp.mon?.name ?? ""); value: lamp.mon?.level ?? 0; onMoved: v => Screens.set(lamp.mon.bus, v) } }
                Label { text: Math.round((lamp.mon?.level ?? 0) * 100); font.family: "Maerz Mono"; Layout.preferredWidth: 30; horizontalAlignment: Text.AlignRight }
            }
        }

        Rectangle {
            visible: !!root.player; Layout.fillWidth: true; implicitHeight: 76; color: Cfg.raised; radius: Math.max(0, Cfg.s.radius - 3)
            ClippingRectangle { x: 10; y: 10; width: 56; height: 56; radius: Math.max(0, Cfg.s.radius - 6); color: Cfg.line
                Icon { anchors.centerIn: parent; name: "music"; size: 30 }
                Image { anchors.fill: parent; source: root.player?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop; asynchronous: true } }
            Label { x: 78; y: 17; width: 150; text: root.player?.trackTitle || "Nothing playing"; font.weight: Font.Medium }
            Label { x: 78; y: 39; width: 150; text: root.player?.trackArtist ?? ""; color: Cfg.dim; font.pixelSize: 13 }
            Row { anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                Tap { width: 36; height: 36; tip: "Previous"; onClicked: root.player.previous(); Icon { anchors.centerIn: parent; name: "prev"; size: 22 } }
                Tap { width: 36; height: 36; tip: "Play or pause"; onClicked: root.player.togglePlaying(); Icon { anchors.centerIn: parent; name: root.player?.isPlaying ? "pause" : "play"; size: 22 } }
                Tap { width: 36; height: 36; tip: "Next"; onClicked: root.player.next(); Icon { anchors.centerIn: parent; name: "next"; size: 22 } } }
        }

        GridLayout {
            columns: 4; columnSpacing: 8; rowSpacing: 8; uniformCellWidths: true
            Repeater {
                model: [
                    { icon: "night", label: "Night", on: Cfg.s.night, go: () => Cfg.set("night", !Cfg.s.night) },
                    { icon: "bell", label: "Quiet", on: Cfg.s.quiet, go: () => Cfg.set("quiet", !Cfg.s.quiet) },
                    { icon: Audio.micMuted ? "micoff" : "mic", label: "Mic", on: !Audio.micMuted, go: () => Audio.toggleMic() },
                    { icon: "game", label: "Game", on: Game.on, go: () => Game.manual = !Game.manual },
                    { icon: "focus", label: "Focus", on: Focus.on, go: () => Focus.toggle() },
                    ...(Net.hasVpn ? [{ icon: "shield", label: "VPN", on: !!Net.vpn, go: () => Net.toggleVpn() }] : []),
                    ...(Net.wifi ? [{ icon: "hotspot", label: "Hotspot", on: !!Net.spot, go: () => Net.toggleSpot() }] : [])
                ]
                Tap {
                    id: sw
                    required property var modelData
                    Layout.fillWidth: true; implicitHeight: 68; tip: modelData.label
                    color: hovered ? Cfg.line : Cfg.raised; border.width: modelData.on ? 2 : 0; border.color: Cfg.accent
                    onClicked: modelData.go()
                    Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 10; name: sw.modelData.icon }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 41; text: sw.modelData.label; font.pixelSize: 13; color: sw.modelData.on ? Cfg.text : Cfg.dim }
                }
            }
        }

        Label { visible: !!Net.error; text: Net.error; Layout.fillWidth: true; wrapMode: Text.Wrap; elide: Text.ElideNone; color: Cfg.accent; font.pixelSize: 13 }
        Label { visible: !!Net.spot; text: Net.spot ? "Hotspot " + Net.spot.name + ", password " + Net.spot.password : ""; Layout.fillWidth: true; wrapMode: Text.Wrap; elide: Text.ElideNone; color: Cfg.dim; font.pixelSize: 13 }

        // The phone, while it is in reach.
        Rectangle {
            visible: Phone.there; Layout.fillWidth: true; implicitHeight: 60; color: Cfg.raised; radius: Math.max(0, Cfg.s.radius - 3)
            Icon { x: 14; anchors.verticalCenter: parent.verticalCenter; name: "phone" }
            Label { x: 50; y: 11; width: 150; text: Phone.info.name ?? ""; font.weight: Font.Medium }
            Label { x: 50; y: 32; width: 150; text: (Phone.info.charge ?? 0) + "%" + (Phone.info.charging ? ", charging" : ""); color: Phone.info.charge <= 15 && !Phone.info.charging ? Cfg.accent : Cfg.dim; font.pixelSize: 13 }
            Row { anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                BarTool { width: 36; height: 36; icon: "bell"; tip: "Ring it"; onClicked: Phone.run("ring") }
                BarTool { width: 36; height: 36; icon: "clipboard"; tip: "Send the clipboard"; onClicked: Phone.run("clip") }
                BarTool { width: 36; height: 36; icon: "send"; tip: "Send files"; onClicked: { Ui.open = ""; Phone.run("files"); } } }
        }

        Rectangle {
            visible: Echo.there; Layout.fillWidth: true; implicitHeight: talk.implicitHeight + 20; color: Cfg.raised; radius: Math.max(0, Cfg.s.radius - 3)
            ColumnLayout {
                id: talk
                x: 14; y: 10; width: parent.width - 28; spacing: 8
                RowLayout {
                    spacing: 12
                    Icon { name: "echo" }
                    Label { Layout.fillWidth: true; text: Echo.busy ? (Echo.player.title || "Playing") : "Echo"; font.weight: Font.Medium }
                    BarTool { visible: Echo.busy; implicitWidth: 32; implicitHeight: 32; icon: Echo.player.state === "paused" ? "play" : "pause"; tip: "Play or pause on the Echo"; onClicked: Echo.media(Echo.player.state === "paused" ? "resume" : "pause") }
                    BarTool { visible: Echo.busy; implicitWidth: 32; implicitHeight: 32; icon: "close"; tip: "Stop on the Echo"; onClicked: Echo.media("stop") }
                }
                RowLayout {
                    spacing: 12
                    Icon { name: "volume" }
                    Slide { Layout.fillWidth: true; label: "Echo volume"; value: Echo.volume; onMoved: v => Echo.setVolume(v) }
                    Label { text: Math.round(Echo.volume * 100); font.family: "Maerz Mono"; Layout.preferredWidth: 30; horizontalAlignment: Text.AlignRight }
                }
                Field { Layout.fillWidth: true; hint: "Say something in that room"; input.maximumLength: 80; onSent: { Echo.say(text); text = ""; } }
                Label { visible: !!Echo.note; text: Echo.note; color: Cfg.dim; font.pixelSize: 13 }
            }
        }

        Repeater {
            model: Timers.list
            RowLayout {
                id: tm
                required property var modelData
                Icon { name: "clock"; size: 22 }
                Label { Layout.fillWidth: true; text: tm.modelData.label }
                Label { text: Timers.left(tm.modelData); font.family: "Maerz Mono" }
                Tap { implicitWidth: 60; implicitHeight: 28; tip: "Cancel " + tm.modelData.label; onClicked: Timers.drop(tm.modelData); Label { anchors.centerIn: parent; text: "Cancel"; font.pixelSize: 14 } }
            }
        }

        RowLayout {
            visible: Notes.all.length > 0
            Label { text: Notes.all.length === 1 ? "1 notification" : Notes.all.length + " notifications"; color: Cfg.dim; Layout.fillWidth: true }
            Tap { implicitWidth: 60; implicitHeight: 28; tip: "Clear notifications"; onClicked: Notes.clear(); Label { anchors.centerIn: parent; text: "Clear"; font.pixelSize: 14 } }
        }
        ListView {
            visible: count > 0; Layout.fillWidth: true; implicitHeight: Math.min(contentHeight, Phone.there || Echo.there ? 200 : 300); clip: true; spacing: 10; boundsBehavior: Flickable.StopAtBounds
            model: Notes.groups
            delegate: NoteGroup { required property var modelData; group: modelData; width: ListView.view.width }
        }

        Label { visible: !!root.sure; Layout.alignment: Qt.AlignRight; text: "Click again to " + root.sure.toLowerCase(); color: Cfg.accent; font.weight: Font.Medium }
        // Tools on the left, leaving on the right.
        RowLayout {
            spacing: 2
            BarTool { icon: "settings"; tip: "Settings"; onClicked: Ui.page = Ui.lastPage }
            BarTool { icon: "scan"; tip: "Screenshot"; onClicked: { Ui.open = ""; Snip.start(); } }
            BarTool { icon: "record"; tip: Rec.on ? "Stop recording" : "Record"; active: Rec.on; onClicked: { Ui.open = ""; Rec.toggle(); } }
            BarTool { icon: "drop"; tip: "Pick a colour"; onClicked: Ui.tool("color") }
            Item { Layout.fillWidth: true }
            Repeater {
                model: [ { icon: "lock", tip: "Lock", go: () => Sfx.lock() }, { icon: "logout", tip: "Log out", ask: true, go: () => Sfx.leave("hyprctl dispatch 'hl.dsp.exit()'") },
                    { icon: "restart", tip: "Restart", ask: true, go: () => Sfx.leave("systemctl reboot") }, { icon: "power", tip: "Shut down", ask: true, go: () => Sfx.leave("systemctl poweroff") } ]
                Tap { id: pw; required property var modelData; tip: modelData.tip; active: root.sure === modelData.tip
                    onClicked: { if (modelData.ask && root.sure !== modelData.tip) { root.sure = modelData.tip; unsure.restart(); return; } Ui.open = ""; modelData.go(); }
                    Icon { anchors.centerIn: parent; name: pw.modelData.icon } }
            }
        }
    }
}
