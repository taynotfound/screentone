import QtQuick

// A button that is only a coloured word.
Tap { id: root; property string text; tip: text; width: label.implicitWidth + 20; height: 28; Label { id: label; anchors.centerIn: parent; text: root.text; color: Cfg.accent; font.pixelSize: 14 } }
