import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

// Wallpaper and desktop clock.
PanelWindow {
    id: win
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "tay-wall"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: Cfg.bg

    Image { anchors.fill: parent; visible: Cfg.s.wall === "image"; source: visible && Cfg.s.wallImage ? "file://" + Cfg.s.wallImage : ""; fillMode: Image.PreserveAspectCrop; asynchronous: true }

    // Moves only while you can see it: no windows on this workspace, screen not covered.
    readonly property bool bare: !(Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values.length > 0)
    readonly property bool alive: Cfg.motion && Cfg.s.wallMotion !== "off" && bare
    readonly property var screens: Quickshell.screens
    // The screen without its bar, for the widgets.
    readonly property rect room: { const b = Cfg.bar(screen?.name).side, r = Cfg.s.railSize, e = 14; return Qt.rect(e + (b === "left" ? r : 0), e + (b === "top" ? r : 0), width - 2 * e - (b === "left" || b === "right" ? r : 0), height - 2 * e - (b === "top" || b === "bottom" ? r : 0)); }
    Hills {
        id: dots
        anchors.fill: parent
        visible: Cfg.s.wall === "hills" || Cfg.s.wall === "grid"
        alive: win.alive; speed: Cfg.s.wallMotion === "lively" ? 3 : 1
        dots: Cfg.s.wallDots / 100; hills: Cfg.s.wall === "hills" ? 1 : 0
        hover: spot.containsMouse && win.alive ? 1 : 0
        mouse: Qt.point(spot.mouseX, spot.mouseY)
        hole: face.visible ? Qt.vector4d(face.x - 22, face.y - 22, face.x + face.width + 22, face.y + face.height + 18) : Qt.vector4d(-9, -9, -9, -9)
        Behavior on hover { NumberAnimation { duration: Cfg.motion ? 400 : 0 } }
    }
    MouseArea { id: spot; anchors.fill: parent; hoverEnabled: true; onPressed: m => { if (win.alive) { dots.drop = Qt.point(m.x, m.y); dots.ring = 0; } } }

    SystemClock { id: clock; precision: SystemClock.Minutes }
    Column {
        id: face
        readonly property string at: Cfg.s.clockPlace
        visible: Cfg.s.clock !== "off" && win.screen === Ui.mainScreen
        spacing: Cfg.s.clockSize * 2.4
        readonly property int edge: 56
        readonly property string rail: Cfg.bar(win.screen?.name).side
        readonly property int railX: rail === "left" ? Cfg.s.railSize : 0
        // After login the clock comes from the middle, where the login screen had it.
        property real home: Sfx.fresh ? 0 : 1
        NumberAnimation on home { running: Sfx.fresh; from: 0; to: 1; duration: Cfg.s.motion ? 1400 : 0; easing.type: Easing.InOutCubic }
        readonly property real homeX: at.endsWith("left") ? edge + railX : at.endsWith("right") ? win.width - width - edge - (rail === "right" ? Cfg.s.railSize : 0) : (win.width - width) / 2
        readonly property real homeY: at.startsWith("top") ? edge + (rail === "top" ? Cfg.s.railSize : 0) : at.startsWith("bottom") ? win.height - height - edge - (rail === "bottom" ? Cfg.s.railSize : 0) : (win.height - height) / 2
        x: (win.width - width) / 2 * (1 - home) + homeX * home
        y: (win.height - height) / 2 * (1 - home) + homeY * home
        DotText { visible: Cfg.s.clock === "dots"; text: Qt.formatTime(clock.date, "HH:mm"); pitch: Cfg.s.clockSize; mark: Cfg.accent }
        Text { visible: Cfg.s.clock === "plain"; text: Qt.formatTime(clock.date, "HH:mm"); color: Cfg.text; font.family: "Maerz"; font.weight: Font.Light; font.pixelSize: Cfg.s.clockSize * 11 }
        Text { visible: Cfg.s.clockDate; text: Qt.locale("en_GB").toString(clock.date, "dddd d MMMM"); color: Cfg.text; font.family: "Maerz"; font.weight: Font.Medium; font.pixelSize: Math.max(15, Cfg.s.clockSize * 2.3) }
    }
    Widgets { anchors.fill: parent; wall: win }
}
