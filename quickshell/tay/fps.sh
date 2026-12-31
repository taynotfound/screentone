#!/usr/bin/env bash
# Shows or hides MangoHud in running games:  fps.sh on | off
f=${XDG_CONFIG_HOME:-$HOME/.config}/MangoHud/MangoHud.conf; mkdir -p "$(dirname "$f")"
[ -e "$f" ] || printf '# Made by Screentone. Yours to change.\nfps\nframetime=0\ngpu_stats\ncpu_stats\nposition=top-left\nround_corners=8\nbackground_alpha=0.4\nfont_size=20\n' > "$f"
sed -i -E '/^\s*no_display\b/d' "$f"
[ "$1" = on ] || echo no_display >> "$f"
