#!/usr/bin/env bash
# Runs on the live system after CachyOS is on the disk. $1 is where the new system is mounted.
set -euo pipefail
root=$1; user=$(awk -F: '$3==1000{print $1}' "$root/etc/passwd"); [ -n "$user" ]
rm -rf "$root/opt/tay"; cp -r /opt/tay "$root/opt/tay"
# The stand-in package from build.sh is only needed during the installation
sed -i '/^\[tay-fix\]/,/^Server = file:/d' "$root/etc/pacman.conf"
if arch-chroot "$root" pacman -Q btrfs-assistant-git >/dev/null 2>&1; then
  arch-chroot "$root" pacman -D --asexplicit btrfs-assistant; arch-chroot "$root" pacman -R --noconfirm btrfs-assistant-git
fi
rm -rf "$root/opt/tay/repo" "$root/var/lib/pacman/sync/"tay-fix.db*
chmod 750 "$root/root"
arch-chroot "$root" pacman -S --needed --noconfirm firefox discord || echo "Firefox or Discord is missing. Install it later."   # both are in the bar
bash "$root/opt/tay/iso/boot-menu.sh" "$root"
rule=$root/etc/sudoers.d/99-tay-setup; trap 'rm -f "$rule"' EXIT
echo "$user ALL=(ALL) NOPASSWD: ALL" > "$rule"; chmod 440 "$rule"
# English texts, German dates and numbers, as on the old system
if grep -q Berlin <(readlink "$root/etc/localtime"); then
  sed -i 's/^#\s*\(de_DE.UTF-8 UTF-8\)/\1/' "$root/etc/locale.gen"; arch-chroot "$root" locale-gen >/dev/null
  { echo LANG=en_US.UTF-8; printf 'LC_%s=de_DE.UTF-8\n' NUMERIC TIME MONETARY PAPER NAME ADDRESS TELEPHONE MEASUREMENT IDENTIFICATION; } > "$root/etc/locale.conf"
fi
arch-chroot "$root" runuser -l "$user" -s /bin/bash -c 'mkdir -p ~/.local/share/screentone && cp -r /opt/tay/desktop ~/.local/share/screentone/src && cd ~/.local/share/screentone/src && dbus-run-session bash install.sh'
# The keyboard from the installer, and the welcome screen at the first login
layout=$(sed -n 's/^XKBLAYOUT="\?\([a-z][a-z]\).*/\1/p' "$root/etc/vconsole.conf"); [ -n "$layout" ] || layout=$(sed -n 's/.*"XkbLayout" "\([a-z][a-z]\).*/\1/p' "$root"/etc/X11/xorg.conf.d/*keyboard.conf 2>/dev/null | head -1) || true
arch-chroot "$root" runuser -l "$user" -s /bin/sh -c "echo '{ \"welcomed\": false, \"kbLayout\": \"${layout:-us}\" }' > ~/.config/tay-shell/settings.json"
# The desktop saved on the old PC: settings now, its apps at the first login
if [ -e /run/tay-move.screentone ]; then
  install -m644 /run/tay-move.screentone "$root/opt/tay/move.screentone"
  arch-chroot "$root" runuser -l "$user" -s /bin/bash -c 'python3 ~/.config/quickshell/tay/move.py look /opt/tay/move.screentone && install -m600 /opt/tay/move.screentone ~/.config/tay-shell/move.screentone' || echo "Your saved desktop could not be brought back. Settings, New PC opens it later."
  rm -f "$root/opt/tay/move.screentone"
fi
# Settings, Undo shows the snapshots without a password
arch-chroot "$root" snapper --no-dbus -c root set-config "ALLOW_USERS=$user" SYNC_ACL=yes || true
rm -rf "$root/opt/tay/speech-models"   # now in the home folder
touch /run/tay-desktop-ok
