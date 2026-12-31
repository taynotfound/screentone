pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root
    property int unread: 0
    property list<var> popups: []
    readonly property var all: server.trackedNotifications.values
    function hide(n) { popups = popups.filter(p => p !== n); }
    function clear() { for (const n of [...all]) n.dismiss(); popups = []; }
    NotificationServer {
        id: server
        bodySupported: true; actionsSupported: true; imageSupported: true; keepOnReload: false
        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => root.hide(n));
            if (Ui.open !== "panel") root.unread++;
            const loud = n.urgency === NotificationUrgency.Critical;
            if (n.appName !== "Timer" && !n.hints["suppress-sound"]) Sfx.play(loud ? "urgent" : "notify", "soundNotes", loud);   // timers ring themselves
            if (!(Cfg.s.quiet || Game.on) || loud) root.popups = [n, ...root.popups].slice(0, 4);
        }
    }
}
