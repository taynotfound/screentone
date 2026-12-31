#!/usr/bin/env bash
# Screen tools for the shell: tools.sh text [picture] | color | record [area [gif]] | shot picture | saved picture
say() { notify-send -a "Screen tools" "$@"; }
need() { command -v "$1" >/dev/null || { say "$2 is not installed" "Run: sudo pacman -S $3"; exit 1; }; }
tmp=$(mktemp -d "${XDG_RUNTIME_DIR:-/tmp}/tay-tools.XXXX"); trap 'rm -rf "$tmp"' EXIT
case $1 in
text)   # words or a QR code from the screen to the clipboard
  if [ -n "$2" ]; then mv "$2" "$tmp/shot.png" || exit 1
  else area=$(slurp -d) || exit 0; grim -s 2 -g "$area" "$tmp/shot.png" || exit 1; fi
  out=$(command -v zbarimg >/dev/null && zbarimg -q --raw "$tmp/shot.png" 2>/dev/null); what="QR code copied"
  if [ -z "$out" ]; then
    need tesseract "Text recognition" "tesseract tesseract-data-eng tesseract-data-deu"
    langs=$(tesseract --list-langs 2>/dev/null | grep -xE 'eng|deu' | paste -sd+)
    out=$(tesseract "$tmp/shot.png" - -l "${langs:-eng}" 2>/dev/null | sed -e 's/[[:space:]]*$//' | sed -e '/./,$!d' -e :a -e '/^\n*$/{$d;N;ba' -e '}'); what="Text copied"
  fi
  [ -n "$out" ] || { say "No text found there"; exit 0; }
  printf %s "$out" | wl-copy; say "$what" "${out:0:200}" ;;
color)  # colour of one dot on the screen
  spot=$(slurp -p) || exit 0
  hex="#$(grim -g "$spot" -s 1 -t ppm - | tail -c 3 | od -An -tx1 | tr -d ' \n')"
  printf %s "$hex" | wl-copy
  icon=${XDG_RUNTIME_DIR:-/tmp}/tay-color-${hex#\#}.svg
  echo "<svg xmlns='http://www.w3.org/2000/svg' width='64' height='64'><rect width='64' height='64' rx='14' fill='$hex'/></svg>" > "$icon"
  say -i "$icon" "$hex copied" ;;
record)
  need wf-recorder "Screen recording" wf-recorder
  area=$2; [ -n "$area" ] || area=$(slurp -d -o) || exit 0
  dir=$(xdg-user-dir VIDEOS)/Recordings; mkdir -p "$dir"; file=$dir/$(date +'%F %H-%M-%S').mp4
  codec=(); [ -e /proc/driver/nvidia/version ] && codec=(-c h264_nvenc)
  sink=$(pactl get-default-sink 2>/dev/null); sound=(); [ -n "$sink" ] && sound=("--audio=$sink.monitor")
  echo ready; sleep 0.6   # the start sound stays out of the recording
  wf-recorder "${codec[@]}" "${sound[@]}" -g "$area" -f "$file" >"$tmp/log" 2>&1 & pid=$!
  trap 'kill -INT $pid 2>/dev/null' INT TERM
  sleep 0.4; kill -0 $pid 2>/dev/null && echo started
  wait $pid; while kill -0 $pid 2>/dev/null; do wait $pid; done
  if [ "$3" = gif ] && [ -s "$file" ]; then   # its own colours, 15 pictures a second, at most 960 wide
    ffmpeg -v error -i "$file" -vf "fps=15,scale='min(960,iw)':-1:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4" "${file%.mp4}.gif" 2>>"$tmp/log" && rm "$file" && file=${file%.mp4}.gif && wl-copy --type text/uri-list "file://${file// /%20}"
  fi
  if [ -s "$file" ]; then (exec >/dev/null; [ "$(say -A default=Play "Recording saved" "${file/#$HOME/\~}")" = default ] && xdg-open "$file") & disown
  else say -u critical "Recording failed" "$(tail -2 "$tmp/log")"; fi ;;
copied) # only in the clipboard; the file goes away unless Save is clicked
  trap 'rm -rf "$tmp" "$2"' EXIT
  wl-copy --type image/png < "$2"
  [ "$(say -a Screenshot -i "$2" -A save=Save "Copied")" = save ] || exit 0
  dir=$HOME/Pictures/Screenshots; mkdir -p "$dir"; file=$dir/$(date +'%F %H-%M-%S').png
  if cp "$2" "$file"; then say -i "$file" "Saved" "${file/#$HOME/\~}"; else say -u critical "Could not save the picture" "$file"; fi ;;
shot|saved)
  [ "$1" = shot ] && wl-copy --type image/png < "$2"
  [ "$(say -a Screenshot -i "$2" -A default=Open "$([ "$1" = shot ] && echo "Copied and saved" || echo Saved)" "${2/#$HOME/\~}")" = default ] && xdg-open "$2" ;;
esac
