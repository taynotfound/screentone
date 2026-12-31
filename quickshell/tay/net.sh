#!/usr/bin/env bash
# VPN connections and the hotspot as JSON for Net.qml. The most recently used VPN comes first.
vpns=$(nmcli -t -f TYPE,TIMESTAMP,ACTIVE,UUID,NAME connection show 2>/dev/null | grep -E '^(vpn|wireguard):' | grep -v ':pvpn-' | sort -t: -k2,2nr |
  jq -Rnc '[inputs | capture("^(?<t>[^:]*):(?<s>[^:]*):(?<on>[^:]*):(?<uuid>[^:]*):(?<name>.*)$") | {uuid, name: (.name | gsub("\\\\:"; ":")), on: (.on == "yes")}]')
wifi=$(nmcli -t -f DEVICE,TYPE,STATE device 2>/dev/null | awk -F: '$2=="wifi" && $3!="unmanaged" && $3!="unavailable" {print $1; exit}')
spot=null
if nmcli -t -f NAME connection show --active 2>/dev/null | grep -qx Hotspot; then
  spot=$(nmcli -s -g 802-11-wireless.ssid,802-11-wireless-security.psk connection show Hotspot | jq -Rnc '[inputs] | {name: .[0], password: .[1]}')
fi
jq -nc --argjson vpns "${vpns:-[]}" --arg wifi "$wifi" --argjson spot "$spot" --argjson proton "$(command -v protonvpn-app >/dev/null && echo true || echo false)" '{vpns: $vpns, wifi: $wifi, spot: $spot, proton: $proton}'
