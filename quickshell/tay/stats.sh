#!/usr/bin/env bash
# Every 2 seconds: processor %, memory %, graphics % (-1 without one), processor temperature (0 if unknown)
temp=""; for d in /sys/class/hwmon/*; do case $(cat "$d/name") in k10temp|coretemp|zenpower) temp=$d/temp1_input;; esac; done
amd=$(ls /sys/class/drm/card*/device/gpu_busy_percent 2>/dev/null | head -1); nv=$(command -v nvidia-smi)
t0=0; i0=0
while :; do
  read -r _ a b c i w q s st _ < /proc/stat; t=$((a+b+c+i+w+q+s+st)); i=$((i+w))
  mem=$(awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{print int((t-a)*100/t)}' /proc/meminfo)
  if [ -n "$amd" ]; then gpu=$(<"$amd"); elif [ -n "$nv" ]; then gpu=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -1); else gpu=-1; fi
  [ "$t0" -gt 0 ] && echo "$(( (100*((t-t0)-(i-i0))) / (t-t0>0?t-t0:1) )) $mem ${gpu:--1} $(( $(cat "$temp" 2>/dev/null || echo 0) / 1000 ))"
  t0=$t; i0=$i; sleep 2
done
