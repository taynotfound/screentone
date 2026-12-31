#!/usr/bin/env bash
# Offers the shell's sounds to other apps as the sound theme "screentone". Links, so new sounds arrive by themselves.
set -e
from="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/tay/sounds"; T="${XDG_DATA_HOME:-$HOME/.local/share}/sounds/screentone"
mkdir -p "$T/stereo"
printf '[Sound Theme]\nName=Screentone\nInherits=freedesktop\nDirectories=stereo\n\n[stereo]\nOutputProfile=stereo\n' > "$T/index.theme"
while read -r sound names; do for n in $names; do ln -sfn "$from/$sound.wav" "$T/stereo/$n.wav"; done; done <<'L'
startup desktop-login service-login
goodbye desktop-logout service-logout
notify message message-new-instant message-new-email message-highlight message-contact-in dialog-information dialog-question complete complete-download completion-success outcome-success
urgent dialog-warning dialog-warning-auth message-attention battery-low battery-caution phone-incoming-call
error dialog-error dialog-error-critical dialog-error-serious completion-fail outcome-failure bell bell-window-system
timer alarm-clock-elapsed
shutter screen-capture camera-shutter
volume audio-volume-change button-pressed
plug device-added power-plug
unplug device-removed power-unplug
L
command -v gsettings >/dev/null && gsettings set org.gnome.desktop.sound theme-name screentone || true
command -v kwriteconfig6 >/dev/null && kwriteconfig6 --file kdeglobals --group Sounds --key Theme screentone || true
