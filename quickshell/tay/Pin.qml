import QtQuick
import Quickshell
import Quickshell.Hyprland

// A picture that stays above everything. Drag to move, drag an edge to resize, double or right click to close.
FloatingWindow {
    id: win
    required property var modelData
    title: "Pinned picture " + modelData.id
    implicitWidth: modelData.w; implicitHeight: modelData.h
    minimumSize: Qt.size(40, 40)
    color: Cfg.bg
    onVisibleChanged: if (!visible) Snip.unpin(modelData)
    Timer { running: true; interval: 80; onTriggered: Ui.hypr(`hl.dsp.window.move({ x = ${win.modelData.x}, y = ${win.modelData.y}, window = "title:^${win.title}$" })`) }   // exactly where it was on the screen
    Image { anchors.fill: parent; source: "file://" + win.modelData.file; fillMode: Image.PreserveAspectFit; mipmap: true }
    HoverHandler { cursorShape: Qt.SizeAllCursor }
    DragHandler { target: null; onActiveChanged: if (active) win.startSystemMove() }
    TapHandler { onDoubleTapped: Snip.unpin(win.modelData) }
    TapHandler { acceptedButtons: Qt.RightButton; onTapped: Snip.unpin(win.modelData) }
}
