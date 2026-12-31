//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

// The lock screen, a program of its own: a restart of the desktop never opens the PC. Started by lock.sh.
ShellRoot {
    id: root
    property string words: ""
    property string hint: ""
    signal wrong()
    PamContext {
        id: pam
        config: Quickshell.env("TAY_LOCK_PAM") ? "test" : "hyprlock"
        configDirectory: Quickshell.env("TAY_LOCK_PAM") || "/etc/pam.d"
        onPamMessage: if (responseRequired) respond(root.words)
        onCompleted: r => {
            root.words = "";
            if (r === PamResult.Success) { lock.locked = false; done.running = true; }
            else { root.hint = r === PamResult.MaxTries ? "Too many tries. Wait a moment." : "That was not it"; root.wrong(); }
        }
        onError: { root.words = ""; root.hint = "Checking the password failed. Try again."; root.wrong(); }
    }
    // The note tells lock.sh that this was no crash.
    Process { id: done; command: ["touch", Quickshell.env("XDG_RUNTIME_DIR") + "/tay-unlocked"]; onExited: Qt.quit() }
    WlSessionLock {
        id: lock
        locked: true
        WlSessionLockSurface {
            color: Cfg.bg
            LockFace {
                id: face
                anchors.fill: parent; hint: root.hint; busy: pam.active
                onTyped: root.hint = ""
                onSent: p => { root.words = p; pam.start(); }
                Component.onCompleted: focusIt()
                Connections { target: root; function onWrong() { face.text = ""; face.wrong(); face.focusIt(); } }
            }
        }
    }
}
