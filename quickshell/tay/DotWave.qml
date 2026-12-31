import QtQuick

// Claude's voice as a dot grid: follows your voice, rolls while thinking, swings while speaking.
Canvas {
    id: root
    property string mode: "idle"   // idle, listening, thinking, acting, speaking, asking, paused
    property real level: 0
    property int cols: 16
    property int rows: 5
    property real pitch: 7
    property color on: Cfg.accent
    property real t: 0
    property var past: new Array(cols).fill(0)
    implicitWidth: cols * pitch; implicitHeight: rows * pitch
    onModeChanged: { past = new Array(cols).fill(0); requestPaint(); }
    onOnChanged: requestPaint()
    Timer {
        running: root.visible && Cfg.s.motion && !["idle", "asking", "paused"].includes(root.mode); repeat: true; interval: 40
        onTriggered: { root.t += 0.04; root.past = [...root.past.slice(1), root.level]; root.requestPaint(); }
    }
    onPaint: {
        const c = getContext("2d"); c.reset();
        const mid = (rows - 1) / 2;
        for (let x = 0; x < cols; x++) {
            const edge = Math.sin(Math.PI * (x + 0.5) / cols);
            let h = 0;
            if (mode === "listening") h = Math.min(1, past[x] * 1.6) * (0.5 + edge / 2);
            else if (mode === "speaking") h = edge * (0.45 + 0.45 * Math.sin(t * 9 + x * 0.9) * Math.sin(t * 5.3 + x * 0.35));
            for (let y = 0; y < rows; y++) {
                const d = Math.abs(y - mid);
                let lit = d <= h * (mid + 0.4);
                if (mode === "thinking" || mode === "acting") lit = Math.abs(y - mid - Math.sin(t * 5 - x * 0.55) * mid) < 0.6;
                c.fillStyle = lit ? on : Cfg.line;
                c.beginPath(); c.arc((x + 0.5) * pitch, (y + 0.5) * pitch, lit ? pitch * 0.34 : pitch * 0.2, 0, 7); c.fill();
            }
        }
    }
}
