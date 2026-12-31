import QtQuick
import Quickshell.Io

// Warm screen tint. Restarts whenever the switch or temperature changes.
Process {
    id: p
    property int temp: Cfg.s.nightTemp
    property bool wanted: Cfg.ready && Cfg.s.night
    command: ["hyprsunset", "-t", String(temp)]
    running: wanted
    onTempChanged: if (wanted) { running = false; again.restart(); }
    property Timer again: Timer { interval: 300; onTriggered: p.running = Qt.binding(() => p.wanted) }
}
