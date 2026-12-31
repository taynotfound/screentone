#!/usr/bin/env bash
# Locks the screen with lock.qml. If that ever breaks, hyprlock takes over, so the PC never stays open.
cd "$(dirname "$0")" || exit
exec 9>"$XDG_RUNTIME_DIR/tay-lock"; flock -n 9 || exit 0   # locked already
rm -f "$XDG_RUNTIME_DIR/tay-unlocked"
TAY_LOCK=1 QS_DISABLE_CRASH_HANDLER=1 qs -p "$PWD/lock.qml" >"$XDG_RUNTIME_DIR/tay-lock.log" 2>&1 9>&-
[ -e "$XDG_RUNTIME_DIR/tay-unlocked" ] && { rm -f "$XDG_RUNTIME_DIR/tay-unlocked"; exit 0; }
exec hyprlock 9>&-
