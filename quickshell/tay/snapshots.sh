#!/usr/bin/env bash
# Snapshots of the system for Settings, Undo:  snapshots.sh list | allow | make name | back number | restore number
# "restore" runs as root and is only called by "back".
case ${1:-} in
list)
  command -v snapper >/dev/null || { echo '{"why":"none"}'; exit; }
  snapper --csvout list-configs 2>/dev/null | grep -q '^root,' || { echo '{"why":"none"}'; exit; }
  # "post" is the other half of a "pre", so it is left out
  snapper -c root --iso --jsonout list --disable-used-space 2>/dev/null |
    jq -ce '{list: [.root | sort_by(-.number)[] | select(.number > 0 and .type != "post") | {n: .number, date, name: .description, own: (.type == "single")}][:40]}' 2>/dev/null || echo '{"why":"allow"}' ;;
allow)  # lets this person see and make snapshots without a password; going back still asks
  exec pkexec snapper -c root set-config "ALLOW_USERS=$USER" SYNC_ACL=yes ;;
make)
  snapper -c root create -c number -d "${2:-By hand}" ;;
back)
  [[ ${2:-} =~ ^[0-9]+$ ]] || exit 1
  p=$(printf '\033[35m'); o=$(printf '\033[0m')
  echo "${p}Go back to snapshot $2${o}"; echo
  snapper -c root --iso list --disable-used-space 2>/dev/null | awk -F'[|│]' -v n="$2" '$1+0==n{print "  " $0}' | cut -c1-150; echo
  echo "Apps and system files become what they were then. Your own files in $HOME stay as they are."
  echo "The system from now is kept as a snapshot too, so this can be undone. It needs a restart."; echo
  read -rp "Type yes to go back: " a; [ "$a" = yes ] || { echo "Nothing was changed."; exit; }
  sudo bash "$(readlink -f "$0")" restore "$2" || { echo; echo "That did not work. Nothing else was changed."; exit 1; }
  echo; read -rp "Done. Restart now? Type yes: " a; [ "$a" = yes ] && systemctl reboot ;;
restore)
  [ "$(id -u)" = 0 ] && [[ ${2:-} =~ ^[0-9]+$ ]] && [ -d "/.snapshots/$2/snapshot" ] || { echo "Snapshot $2 is gone."; exit 1; }
  export QT_QPA_PLATFORM=offscreen LC_ALL=C.UTF-8
  snapper -c root create -c number -d "Before going back" || exit 1   # so the page can undo this too
  systemctl stop btrfs-assistant-helper 2>/dev/null   # it remembers an old list and would not know new snapshots
  ! pgrep -x btrfs-assistant >/dev/null || { echo "Close Btrfs Assistant first."; exit 1; }
  row=$(btrfs-assistant -l 2>/dev/null | awk -v p="/$2/snapshot" '{for (i = 1; i <= NF; i++) if (substr($i, length($i) - length(p) + 1) == p) {print $1; exit}}')
  [ -n "$row" ] || { echo "Btrfs Assistant does not know snapshot $2."; exit 1; }
  id=$(btrfs subvolume show "/.snapshots/$2/snapshot" | awk '/^\tUUID:/{print $2}')
  btrfs-assistant -r "$row" || exit 1
  # The system for the next start has to be made from that snapshot
  new=$(btrfs subvolume list -q / | grep -v '/\.snapshots/' | awk -v id="$id" '{for (i = 1; i < NF; i++) if ($i == "parent_uuid" && $(i+1) == id) print $NF}')
  [ -n "$new" ] || { echo "The system for the next start is not snapshot $2."; exit 1; }
  # Snapshots before an update are made while pacman runs, so its lock is in them and would block every later update
  top=$(mktemp -d); mount -o subvolid=5 "$(findmnt -nvo SOURCE /)" "$top" && { rm -f "$top/$new/var/lib/pacman/db.lck"; umount "$top"; }; rmdir "$top"
  # The kernel is on another partition, so it has to go back as well
  if command -v limine-snapper-restore >/dev/null; then limine-snapper-restore --kernels "$2"; fi ;;
*) sed -n 2,3p "$0" ;;
esac
