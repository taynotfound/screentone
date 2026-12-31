#!/usr/bin/env bash
# Builds the ISO. Run on Arch or CachyOS with archiso, grub, git, base-devel and squashfs-tools installed, about 20 GB free.
# Usage: build.sh [folder for the finished ISO]. Speech models are included if they lie next to the desktop folder.
set -euo pipefail
here=$(cd "$(dirname "$(readlink -f "$0")")/.."; pwd); out=${1:-$PWD}; W=${TMPDIR:-$HOME}/tay-iso
# A stopped build can leave the system's own /dev mounted in here; deleting through that would be bad
! findmnt -rno TARGET | grep -q "^$W/" || { echo "Something is still mounted in $W. Unmount it first: sudo umount -R (or restart)"; exit 1; }
[ ! -d "$W" ] || sudo rm -rf --one-file-system "${W:?}"
mkdir -p "$W"; git clone -q --depth 1 https://github.com/cachyos/cachyos-live-iso.git "$W/src"
P=$W/src/archiso; R=$P/airootfs
curl -sSfL https://github.com/CachyOS/CachyOS-PKGBUILDS/raw/master/cachyos-mirrorlist/cachyos-mirrorlist -o "$R/etc/pacman.d/cachyos-mirrorlist"
ln -sf /dev/null "$R/etc/systemd/system/cachyos-rate-mirrors.timer"

# Packages: CachyOS's list without KDE, its installer and the second kernel, plus the desktop's own
grep -vE '^(#|$)|plasma|calamares|kde|zfs|cachyos-lts|cachyos-hello|cachyos-emerald|^(bluedevil|breeze-gtk|gcc|gparted|partitionmanager|kate|kcalc|kinfocenter|konsole|kscreen|kxkb2locale1|spectacle|orca|clonezilla|occt|virtualbox-guest-utils|open-vm-tools|hyperv|cloud-init|firefox|alacritty|irssi|noto-fonts-cjk|xdg-user-dirs-gtk)$' "$P/packages_desktop.x86_64" > "$P/packages.x86_64"
cat "$here/packages.txt" - >> "$P/packages.x86_64" <<<$'firefox\ngum\njq'
sort -uo "$P/packages.x86_64" "$P/packages.x86_64"

# One kernel, own names
rm -f "$R/etc/modules-load.d/zfs.conf" "$R/etc/mkinitcpio.d/linux.preset" "$R"/etc/plasmalogin.conf* -r "$R/etc/pacman.d/hooks/90-cachyos-live-kwin-keyboard.hook" "$R/usr/local/bin/calamares-online.sh" "$R"/etc/skel/.config
python3 - "$P" <<'PY'
import re,sys,pathlib
P=pathlib.Path(sys.argv[1])
g=(P/'grub/grub.cfg').read_text()
for i in ("--id 'cachyos-lts'",'(CLI)"'):   # both use the kernel that is left out
    g=re.sub(r'menuentry "[^\n]*'+re.escape(i)+r'.*?\n}\n','',g,count=1,flags=re.S)
g=g.replace('Welcome to CachyOS $CACHYOS_VERSION Live ISO $bios_or_uefi','Try or install').replace('menuentry "CachyOS" ','menuentry "Start Screentone" ').replace('CachyOS Legacy Hardware (GPU nomodeset)','Start with simple graphics')
g=re.sub(r'(\n\s*terminal_output gfxterm\n)',r'\1    insmod png\n    if background_image "${prefix}/splash.png"; then\n        set color_normal=light-gray/black\n        set color_highlight=white/magenta\n        set menu_color_normal=light-gray/black\n        set menu_color_highlight=white/magenta\n    fi\n',g,count=1)
(P/'grub/grub.cfg').write_text(g)
for f in P.rglob('*'):
    if f.is_file() and f.suffix in ('.cfg','.conf') and b'cachyos-lts' in f.read_bytes(): f.write_text(f.read_text().replace('cachyos-lts','cachyos'))
d=P/'profiledef.sh'; t=d.read_text()
t=t.replace('iso_name="cachyos"','iso_name="screentone"').replace('iso_label="COS_','iso_label="STONE_')
t=re.sub(r"airootfs_image_tool_options=.*","airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')",t)
t=re.sub(r'\n[^\n]*calamares-online[^\n]*','',t).replace('file_permissions=(','file_permissions=(\n  ["/usr/local/bin/tay-install"]="0:0:755"\n  ["/opt/tay/iso/after-install.sh"]="0:0:755"')
d.write_text(t)
PY

cp "$here/iso/splash.png" "$P/grub/splash.png"; cp "$here/iso/splash.png" "$P/syslinux/splash.png"

# The desktop, for the live system and for the new one
mkdir -p "$R/opt/tay" "$R/usr/share/applications"
if [ -d "$here/.git" ]; then   # only what is committed, with a way to updates
  git clone -q --no-local --depth 1 "file://$here" "$R/opt/tay/desktop"
  git -C "$R/opt/tay/desktop" remote set-url origin https://github.com/taynotfound/screentone.git
else cp -r "$here" "$R/opt/tay/desktop"; fi
cp -r "$R/opt/tay/desktop/iso" "$R/opt/tay/iso"; rm -f "$R/opt/tay/iso/build.sh"
find "$R/opt/tay" -name __pycache__ -prune -exec rm -r {} +
if [ -d "$here/../speech-models" ]; then cp -rL "$here/../speech-models" "$R/opt/tay/"; else echo "NOTE: no speech-models next to the desktop folder, so Claude will have no voice"; fi
mv "$R/opt/tay/iso/tay-install" "$R/usr/local/bin/"
printf '[Desktop Entry]\nType=Application\nName=Install Screentone\nExec=kitty --class tay-install -o font_size=13 tay-install\nIcon=system-software-install\nCategories=System;\n' > "$R/usr/share/applications/tay-install.desktop"
# shortcut: cachyos-installer 0.13.1 asks for btrfs-assistant-git, which is now called btrfs-assistant. This stand-in
# pulls in the new one; after-install.sh takes it out again. It also brings
# an empty package list to the new system, or refreshing packages there (chwd, for the graphics driver) would fail. Drop both once the installer asks for the new name.
mkdir -p "$W/fix" "$R/opt/tay/repo"
printf 'pkgname=btrfs-assistant-git\npkgver=1\npkgrel=1\npkgdesc="Stand-in for btrfs-assistant"\narch=(any)\ndepends=(btrfs-assistant)\npackage() { mkdir -p "$pkgdir/opt/tay/repo"; tar czf "$pkgdir/opt/tay/repo/tay-fix.db" -T /dev/null; }\n' > "$W/fix/PKGBUILD"
(cd "$W/fix"; PKGDEST="$R/opt/tay/repo" PKGEXT=.pkg.tar.zst makepkg -df --noconfirm)
repo-add -q "$R/opt/tay/repo/tay-fix.db.tar.gz" "$R"/opt/tay/repo/*.pkg.tar.zst
printf '\n[tay-fix]\nSigLevel = Optional TrustAll\nServer = file:///opt/tay/repo\n' >> "$R/etc/pacman.conf"

S=$R/etc/skel; (cd "$here"; HOME=$S XDG_CONFIG_HOME= DBUS_SESSION_BUS_ADDRESS=/dev/null bash install.sh --config-only >/dev/null 2>&1 || true)
[ -f "$S/.config/hypr/hyprland.lua" ]
printf '\n-- Live system: open the installer right away\nhl.on("hyprland.start", function() hl.exec_cmd("kitty --class tay-install -o font_size=13 tay-install") end)\n' >> "$S/.config/hypr/hyprland.lua"
echo '{ "pinned": ["tay-install", "org.kde.dolphin", "firefox", "kitty"], "welcomed": true }' > "$S/.config/tay-shell/settings.json"
echo '[ "$(tty)" != /dev/tty1 ] || exec start-hyprland' >> "$S/.bash_profile"
echo screentone > "$R/etc/hostname"; echo "Screentone live system. Install with: tay-install" > "$R/etc/motd"

# CachyOS's own fix: no Arch key refresh timer on the ISO
sed 's/_run_once _make_customize_airootfs/&\n\trm -f "${pacstrap_dir}\/usr\/lib\/systemd\/system\/timers.target.wants\/archlinux-keyring-wkd-sync.timer"/' /usr/bin/mkarchiso > "$W/mkarchiso"; chmod +x "$W/mkarchiso"
sudo "$W/mkarchiso" -v -w "$W/work" -o "$out" "$P"
sudo rm -rf "${W:?}/work"
