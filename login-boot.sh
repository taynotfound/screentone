#!/usr/bin/env bash
# Installs the login screen and the boot screen in the desktop's colours. Asks for the password once. Run it again after changing colours.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
theme=${XDG_CONFIG_HOME:-$HOME/.config}/tay-shell/theme.json
hue() { { grep -oE "\"$1\": \"#[0-9a-f]{6}\"" "$theme" 2>/dev/null || echo "#$2\""; } | tail -c 8 | head -c 6; }
bg=$(hue bg 161618) text=$(hue text f2f2f2) accent=$(hue accent a978ff)

if command -v sddm >/dev/null; then
  L=/usr/share/sddm/themes/tay; sudo mkdir -p "$L" /etc/sddm.conf.d
  sudo cp sddm/* quickshell/tay/DotText.qml quickshell/tay/wall.frag.qsb fonts/*.ttf "$L/"
  # The desktop writes its colours into this one file, and only this user may.
  [ -e "$L/theme.conf.user" ] || sudo cp sddm/theme.conf "$L/theme.conf.user"
  sudo sed -i "s/^bg=.*/bg=#$bg/; s/^raised=.*/raised=#$(hue raised 1f1f22)/; s/^line=.*/line=#$(hue line 2c2c30)/; s/^text=.*/text=#$text/; s/^dim=.*/dim=#$(hue dim 9a9aa2)/; s/^accent=.*/accent=#$accent/" "$L/theme.conf.user"
  sudo chown "$(id -un)" "$L/theme.conf.user"
  printf '[Theme]\nCurrent=tay\n' | sudo tee /etc/sddm.conf.d/tay.conf >/dev/null
  echo "Login screen: done"
fi

if command -v plymouth-set-default-theme >/dev/null; then
  B=/usr/share/plymouth/themes/screentone; tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  mkdir -p "$tmp/boot" "$tmp/quickshell/tay"; cp boot/* "$tmp/boot"; cp quickshell/tay/DotText.qml "$tmp/quickshell/tay"
  if [ "$bg$text$accent" != 161618f2f2f2a978ff ] && ! python3 "$tmp/boot/make.py" "$bg" "$text" "$accent"; then
    echo "Pillow is missing, so the boot screen keeps the normal colours"; bg=161618 text=f2f2f2
  fi
  part() { printf '%.3f, %.3f, %.3f' $(for i in 0 2 4; do echo "$((16#${1:$i:2}))e0"; done | awk '{print $1/255}'); }
  LC_ALL=C sed -i "s/@BG@/$(LC_ALL=C part "$bg")/; s/@INK@/$(LC_ALL=C part "$text")/" "$tmp/boot/screentone.script"
  sudo mkdir -p "$B" /usr/share/fonts/maerz; sudo cp fonts/*.ttf /usr/share/fonts/maerz/; sudo fc-cache
  sudo cp "$tmp"/boot/*.{png,script,plymouth} "$B/"; sudo chmod -R a+rX "$B"
  sudo plymouth-set-default-theme screentone
  if command -v limine-mkinitcpio >/dev/null; then sudo limine-mkinitcpio; else sudo mkinitcpio -P; fi   # the boot screen lives in the start image
  grep -qE '^HOOKS=.*plymouth' /etc/mkinitcpio.conf || echo "Add the word plymouth to HOOKS in /etc/mkinitcpio.conf, then run: sudo mkinitcpio -P"
  grep -qsw splash /proc/cmdline /etc/default/limine /etc/default/grub /etc/kernel/cmdline || echo "The boot screen shows once the word splash is in the kernel's options"
  echo "Boot screen: done"
fi
