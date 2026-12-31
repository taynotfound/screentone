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
    ShaderEffect {
        id: dots
        anchors.fill: parent
        visible: Cfg.s.wall === "hills" || Cfg.s.wall === "grid"
        property real time: 0
        property real dots: Cfg.s.wallDots / 100
        property real hills: Cfg.s.wall === "hills" ? 1 : 0
        property real rise: 1
        property real hover: spot.containsMouse && win.alive ? 1 : 0
        property real ring: 9
        property size size: Qt.size(width, height)
        property point mouse: Qt.point(spot.mouseX, spot.mouseY)
        property point drop: Qt.point(0, 0)
        property vector4d hole: face.visible ? Qt.vector4d(face.x - 22, face.y - 22, face.x + face.width + 22, face.y + face.height + 18) : Qt.vector4d(-9, -9, -9, -9)
        property color accent: Cfg.accent
        property color ground: Cfg.bg
        property color ink: Cfg.text
        fragmentShader: Qt.resolvedUrl("wall.frag.qsb")
        Behavior on hover { NumberAnimation { duration: Cfg.motion ? 400 : 0 } }
        NumberAnimation on rise { running: Cfg.s.motion && Cfg.s.wallMotion !== "off"; from: 0; to: 1; duration: Game.on ? 0 : 1400; easing.type: Easing.OutCubic }
        // 30 pictures a second are enough for dots and keep the graphics card asleep.
        Timer { running: win.alive && dots.visible; repeat: true; interval: 33; onTriggered: { dots.time += 0.033 * (Cfg.s.wallMotion === "lively" ? 3 : 1); if (dots.ring < 9) dots.ring += 0.033; } }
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
        x: at.endsWith("left") ? edge + railX : at.endsWith("right") ? win.width - width - edge - (rail === "right" ? Cfg.s.railSize : 0) : (win.width - width) / 2
        y: at.startsWith("top") ? edge + (rail === "top" ? Cfg.s.railSize : 0) : at.startsWith("bottom") ? win.height - height - edge - (rail === "bottom" ? Cfg.s.railSize : 0) : (win.height - height) / 2
        DotText { visible: Cfg.s.clock === "dots"; text: Qt.formatTime(clock.date, "HH:mm"); pitch: Cfg.s.clockSize; mark: Cfg.accent }
        Text { visible: Cfg.s.clock === "plain"; text: Qt.formatTime(clock.date, "HH:mm"); color: Cfg.text; font.family: "Maerz"; font.weight: Font.Light; font.pixelSize: Cfg.s.clockSize * 11 }
        Text { visible: Cfg.s.clockDate; text: Qt.locale("en_GB").toString(clock.date, "dddd d MMMM"); color: Cfg.text; font.family: "Maerz"; font.weight: Font.Medium; font.pixelSize: Math.max(15, Cfg.s.clockSize * 2.3) }
    }
    Widgets { anchors.fill: parent; wall: win }
}
