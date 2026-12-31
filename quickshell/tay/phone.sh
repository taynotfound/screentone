#!/usr/bin/env bash
# The phone in the quick panel: look | ring | clip | files, the last three with the phone's id and name.
bus=org.kde.kdeconnect; root=/modules/kdeconnect
say() { notify-send -a Phone "$@"; }
prop() { busctl --user get-property $bus "$root/devices/$1/battery" $bus.device.battery "$2" 2>/dev/null | cut -d' ' -f2; }
case $1 in
look)   # the first paired phone in reach that has a battery
  while IFS=$'\t' read -r id name; do
    charge=$(prop "$id" charge); [ "${charge:--1}" -ge 0 ] || continue
    jq -nc --arg id "$id" --arg name "$name" --argjson charge "$charge" --argjson charging "$(prop "$id" isCharging)" '$ARGS.named'; exit
  done < <(busctl --user --json=short call $bus $root $bus.daemon deviceNames bb true true 2>/dev/null | jq -r '.data[0] | to_entries[] | [.key, .value] | @tsv')
  echo '{}' ;;
ring) kdeconnect-cli -d "$2" --ring >/dev/null || say -u critical "$3 does not answer" ;;
clip) if kdeconnect-cli -d "$2" --send-clipboard >/dev/null; then say "Clipboard sent" "Paste it on $3"; else say -u critical "$3 does not answer"; fi ;;
files)
  picked=$(zenity --file-selection --multiple --separator=$'\n' --title="Send to $3") || exit 0
  n=0; while IFS= read -r f; do kdeconnect-cli -d "$2" --share "$f" >/dev/null && n=$((n+1)); done <<<"$picked"
  if [ $n -gt 0 ]; then say "Sending to $3" "$([ $n = 1 ] && basename "$picked" || echo "$n files")"; else say -u critical "$3 does not answer"; fi ;;
esac
