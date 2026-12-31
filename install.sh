#!/usr/bin/env bash
# Installs Screentone on CachyOS or Arch for the current user. Existing configs are kept as *.before-tay.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
C=${XDG_CONFIG_HOME:-$HOME/.config}
if [ "${1:-}" != --config-only ]; then
  sudo pacman -S --needed --noconfirm - < packages.txt
  # Lets the logged-in person (not the whole input group) create the virtual mouse Claude clicks with.
  echo 'KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess", OPTIONS+="static_node=uinput"' | sudo tee /etc/udev/rules.d/70-tay-uinput.rules >/dev/null
  echo uinput | sudo tee /etc/modules-load.d/tay-uinput.conf >/dev/null
  sudo systemctl --global enable ydotool
  if ! sudo systemd-detect-virt -qr; then   # the ISO runs this inside the new system before its first start
    sudo udevadm control --reload; sudo modprobe uinput; sudo udevadm trigger --settle /dev/uinput
    systemctl --user daemon-reload; systemctl --user start ydotool
  fi
  if command -v sddm >/dev/null; then   # login screen
    L=/usr/share/sddm/themes/tay; sudo mkdir -p "$L" /etc/sddm.conf.d
    sudo cp sddm/* quickshell/tay/DotText.qml quickshell/tay/wall.frag.qsb fonts/*.ttf "$L/"
    # The desktop writes its colours into this one file, and only this user may.
    [ -e "$L/theme.conf.user" ] || sudo cp sddm/theme.conf "$L/theme.conf.user"; sudo chown "$(id -un)" "$L/theme.conf.user"
    printf '[Theme]\nCurrent=tay\n' | sudo tee /etc/sddm.conf.d/tay.conf >/dev/null
  fi
fi
put() { # source, target
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && ! diff -rq "$1" "$2" >/dev/null; then
    local old="$2.before-tay"; [ -e "$old" ] && old="$old.$(date +%Y%m%d-%H%M%S)"   # a second run keeps your later changes too
    cp -a "$2" "$old"
  fi
  rm -rf "$2"; cp -r "$1" "$2"
}
put hypr/hyprland.lua "$C/hypr/hyprland.lua"
put hypr/hyprlock.conf "$C/hypr/hyprlock.conf"
put quickshell/tay "$C/quickshell/tay"
put kitty/kitty.conf "$C/kitty/kitty.conf"
put fish/tay.fish "$C/fish/conf.d/tay.fish"
put fish/starship.toml "$C/starship.toml"
put nvim "$C/nvim"
put btop/btop.conf "$C/btop/btop.conf"
put btop/tay.theme "$C/btop/themes/tay.theme"
put gtk/kdeglobals "$C/kdeglobals"
put fastfetch/globe.py "$C/fastfetch/globe.py"
put fastfetch/config.jsonc "$C/fastfetch/config.jsonc"
mkdir -p "$HOME/.local/share/applications" "$C/menus"; cp apps/tay-settings.desktop "$HOME/.local/share/applications/"
mkdir -p "$HOME/.local/bin"; [ -e "$HOME/.local/bin/claude-desktop" ] || install -m755 apps/claude-desktop "$HOME/.local/bin/"
[ -e "$C/mimeapps.list" ] || cp apps/mimeapps.list "$C/mimeapps.list"   # which app opens which file
[ -e "$C/menus/applications.menu" ] || ln -s /etc/xdg/menus/plasma-applications.menu "$C/menus/applications.menu"   # lets Dolphin find apps
A="$HOME/.local/share/tay-claude"; mkdir -p "$A"; rm -rf "$A/app"; cp -r claude "$A/app"
if [ "${1:-}" != --config-only ]; then
  [ -x "$A/venv/bin/python" ] || uv venv -q --clear "$A/venv"
  uv pip install -q --python "$A/venv/bin/python" sherpa-onnx==2.0.4 numpy
  # Neovim's extensions and languages, so its first start is ready
  timeout 600 nvim --headless '+lua if TayLangs then TayLangs:wait(500000) end' +qa >/dev/null 2>&1 || echo "Neovim will fetch its extensions when you first open it."
  # Speech models (782 MB) come from the backup drive: next to this folder, or TAY_MODELS=/path
  M=${TAY_MODELS:-../speech-models}
  if [ -d "$M" ]; then mkdir -p "$A/models"; cp -rn "$M"/. "$A/models/"
  elif [ ! -d "$A/models" ]; then echo "No speech models found, so Claude's voice is off. Typing works. Run again with TAY_MODELS=/path"; fi
  command -v claude >/dev/null || sudo pacman -S --needed --noconfirm claude-code || echo "Install Claude Code yourself, then run: claude auth login"
fi
mkdir -p "$HOME/.local/share/fonts/maerz" "$C/tay-shell"
cp fonts/*.ttf "$HOME/.local/share/fonts/maerz/"; fc-cache -f
if command -v gsettings >/dev/null; then
  g() { gsettings set org.gnome.desktop.interface "$1" "$2" || true; }
  g color-scheme prefer-dark; g gtk-theme adw-gtk3-dark; g accent-color purple; g icon-theme breeze-dark; g font-name 'Maerz 11'; g monospace-font-name 'JetBrainsMono Nerd Font 11'
fi
bash sound-theme.sh
rm -f "$C/tay-shell/theme.json"   # so the shell gives the fresh configs its colours again
echo "Done. Pick Hyprland on the login screen, or run: start-hyprland"
