#!/usr/bin/env bash
# Limine's menu in the desktop's look. Without default_entry it highlights the group "CachyOS" and never starts by itself.
set -euo pipefail
c=$1/boot/limine.conf; [ -f "$c" ] || exit 0
cp "$1/opt/tay/iso/splash.png" "$1/boot/limine-splash.png"
grep -q '^default_entry:' "$c" || sed -i '0,/^timeout:/s//default_entry: 2\ntimeout:/' "$c"
p='1e1e21;ff6b6b;a978ff;c9a9ff;a978ff;a978ff;c9a9ff;f2f2f2'
sed -i "s/^term_palette: .*/term_palette: $p/; s/^term_palette_bright: .*/term_palette_bright: $p/; s/^term_foreground\(.*\): .*/term_foreground\1: f2f2f2/" "$c"
grep -q '^interface_help_colour' "$c" || sed -i 's/^interface_branding:.*/&\ninterface_help_colour: a978ff\ninterface_help_colour_bright: c9a9ff/' "$c"
