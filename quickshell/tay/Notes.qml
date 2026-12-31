pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root
    property int unread: 0
    signal arrived()             // something that is not held back
    property list<var> popups: []
    readonly property var all: server.trackedNotifications.values
    property var opened: []      // apps whose older notifications are unfolded
    property var replying: null  // the notification being answered
    property string draft: ""
    onReplyingChanged: draft = ""
    function key(n) { return n?.desktopEntry || n?.appName || "Other"; }
    function name(k) { return Apps.entry(k)?.name ?? k; }
    // Newest app first, and inside each app the newest first.
    function group(list) {
        const by = new Map();
        for (const n of list) { const k = key(n); by.has(k) ? by.get(k).push(n) : by.set(k, [n]); }
        return [...by].map(([k, notes]) => ({ key: k, notes: notes }));
    }
    readonly property var groups: group([...all].reverse())
    readonly property var popupGroups: group(popups).slice(0, 4)
    function hide(n) { popups = popups.filter(p => p !== n); if (replying === n) replying = null; }
    function hideApp(k) { popups = popups.filter(p => key(p) !== k); }
    function clear(k) { for (const n of all.filter(n => !k || key(n) === k)) n.dismiss(); }
    function fold(k) { opened = opened.includes(k) ? opened.filter(o => o !== k) : [...opened, k]; }
    function muted(k) { return Cfg.s.mutedApps.includes(k); }
    function mute(k, on) { Cfg.set("mutedApps", on ? [...Cfg.s.mutedApps, k] : Cfg.s.mutedApps.filter(m => m !== k)); if (on) hideApp(k); }
    function reply(n, text) { if (text.trim()) n.sendInlineReply(text.trim()); hide(n); }
    NotificationServer {
        id: server
        bodySupported: true; actionsSupported: true; imageSupported: true; inlineReplySupported: true; keepOnReload: false
        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => root.hide(n));
            if (root.muted(root.key(n))) return;   // only waits in the list
            const loud = n.urgency === NotificationUrgency.Critical;
            if (Focus.on && !loud) return Focus.miss(n);   // told at the end
            if (Ui.open !== "panel") root.unread++;
            root.arrived();
            if (n.appName !== "Timer" && !n.hints["suppress-sound"]) Sfx.play(loud ? "urgent" : "notify", "soundNotes", loud);   // timers ring themselves
            if (!(Cfg.s.quiet || Game.on) || loud) root.popups = [n, ...root.popups];
        }
    }
}
