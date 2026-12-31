import QtQuick

// 5x7 dot-matrix text. Unlit dots stay faintly visible, like a real display.
Canvas {
    id: root
    property string text: ""
    property real pitch: 6
    property real fill: 0.76
    property color on: Cfg.text
    property color off: "transparent"
    property color mark: on      // colour of the colon
    readonly property var font: ({
        "0":[62,65,65,65,62],"1":[0,66,127,64,0],"2":[66,97,81,73,70],"3":[33,65,69,75,49],"4":[24,20,18,127,16],"5":[39,69,69,69,57],
        "6":[60,74,73,73,48],"7":[1,113,9,5,3],"8":[54,73,73,73,54],"9":[6,73,73,41,30],
        "A":[126,17,17,17,126],"B":[127,73,73,73,54],"C":[62,65,65,65,34],"D":[127,65,65,34,28],"E":[127,73,73,73,65],"F":[127,9,9,9,1],
        "G":[62,65,73,73,122],"H":[127,8,8,8,127],"I":[65,127,65],"J":[32,64,65,63,1],"K":[127,8,20,34,65],"L":[127,64,64,64,64],
        "M":[127,2,12,2,127],"N":[127,4,8,16,127],"O":[62,65,65,65,62],"P":[127,9,9,9,6],"Q":[62,65,81,33,94],"R":[127,9,25,41,70],
        "S":[70,73,73,73,49],"T":[1,1,127,1,1],"U":[63,64,64,64,63],"V":[31,32,64,32,31],"W":[63,64,56,64,63],"X":[99,20,8,20,99],
        "Y":[7,8,112,8,7],"Z":[97,81,73,69,67],":":[34],".":[64],"-":[8,8,8],"%":[35,19,8,100,98],"°":[2,5,2]," ":[0,0]
    })
    readonly property var cols: {
        const out = [];
        for (const c of text.toUpperCase()) {
            for (const b of (font[c] ?? font[" "])) out.push([b, c === ":"]);
            out.push([0, false]);
        }
        out.pop();
        return out;
    }
    implicitWidth: Math.max(1, cols.length * pitch)
    implicitHeight: 7 * pitch
    property var shown: []
    property var old: []
    property real turn: 1   // 0 to 1 while the text changes, dot by dot from left to right
    onColsChanged: { old = shown; shown = cols; if (Cfg.motion && old.length === cols.length) flip.restart(); else { flip.stop(); turn = 1; } requestPaint(); }
    onTurnChanged: requestPaint()
    NumberAnimation { id: flip; target: root; property: "turn"; from: 0; to: 1; duration: 700 }
    onOnChanged: requestPaint()
    onOffChanged: requestPaint()
    onMarkChanged: requestPaint()
    onPitchChanged: requestPaint()
    onPaint: {
        const g = getContext("2d");
        g.reset();
        const r = pitch * fill / 2;
        for (let x = 0; x < cols.length; x++) for (let y = 0; y < 7; y++) {
            const lit = cols[x][0] >> y & 1, was = turn < 1 ? old[x][0] >> y & 1 : lit;
            if (lit !== was) {
                const s = Math.max(0, Math.min(1, turn * 1.8 - (x + y) / (cols.length + 7) * 0.8)), size = lit ? s : 1 - s;
                if (size > 0) { g.fillStyle = cols[x][1] ? mark : on; g.beginPath(); g.arc((x + 0.5) * pitch, (y + 0.5) * pitch, r * size, 0, 6.2832); g.fill(); }
                continue;
            }
            if (!lit && off.a === 0) continue;
            g.fillStyle = lit ? (cols[x][1] ? mark : on) : off;
            g.beginPath();
            g.arc((x + 0.5) * pitch, (y + 0.5) * pitch, r, 0, 6.2832);
            g.fill();
        }
    }
}
