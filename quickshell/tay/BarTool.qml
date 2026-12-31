import QtQuick

// A plain icon button on the bar.
Tap { id: root; property string icon; Icon { anchors.centerIn: parent; name: root.icon; size: 24 } }
