import QtQuick

// A card on the desktop. Drag it anywhere, also to another screen; it lands on the dot grid and stays there.
Rectangle {
    id: root
    property string kind
    property var wall                        // the wallpaper window it sits in
    default property alias content: holder.data
    readonly property var spot: Cfg.widget(kind)
    readonly property bool seen: visible && wall.bare
    readonly property var room: wall.room    // the part of the screen beside the bar
    readonly property int grid: 14
    function keep(v, most) { return Math.max(0, Math.min(1, most > 0 ? v / most : 0)); }
    function snap(v) { return Math.round(v / grid) * grid; }
    function rest() { x = Qt.binding(() => room.x + (room.width - width) * (spot?.x ?? 0)); y = Qt.binding(() => room.y + (room.height - height) * (spot?.y ?? 0)); }
    Component.onCompleted: rest()
    width: holder.childrenRect.width + 32; height: holder.childrenRect.height + 28
    radius: Cfg.s.radius + 2; color: Cfg.bg; border.width: 1; border.color: drag.active ? Cfg.accent : Cfg.line
    opacity: drag.active ? 0.85 : 1
    Item { id: holder; x: 16; y: 14; width: childrenRect.width; height: childrenRect.height }
    HoverHandler { cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor }
    DragHandler {
        id: drag
        property point last   // the centroid is already back at 0 when the drag ends
        onCentroidChanged: if (active) last = Qt.point(centroid.scenePosition.x, centroid.scenePosition.y)
        onActiveChanged: {
            if (active) return;
            const p = last, gx = root.wall.screen.x + p.x, gy = root.wall.screen.y + p.y;
            const to = root.wall.screens.find(s => gx >= s.x && gx < s.x + s.width && gy >= s.y && gy < s.y + s.height) ?? root.wall.screen;
            const r = root.room, x = root.snap(root.x + root.wall.screen.x - to.x - r.x), y = root.snap(root.y + root.wall.screen.y - to.y - r.y);
            Cfg.setWidget(root.kind, { screen: to.name, x: root.keep(x, r.width - root.width), y: root.keep(y, r.height - root.height) });
            root.rest();
        }
    }
}
