#!/usr/bin/env bash
# Updates Screentone, and undoes it:   update.sh check | go | back
# Your own changes to the config files stay: old version, new version and yours are merged line by line.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
C=${XDG_CONFIG_HOME:-$HOME/.config}; B=$HOME/.local/share/screentone/before; QS=${QS:-qs}
where() { case $1 in .config/*) echo "$C/${1#.config/}";; *) echo "$HOME/$1";; esac; }
stop() { echo "$*"; exit 1; }

check() {
  local why="" n=0 list=""
  if [ ! -d .git ]; then why="This copy cannot update itself"
  elif ! GIT_TERMINAL_PROMPT=0 timeout 20 git fetch -q 2>/dev/null; then why="No connection to the update server"
  else n=$(git rev-list --count HEAD..@{u}); list=$(git log --format=%s HEAD..@{u}); fi
  jq -nc --arg why "$why" --argjson n "$n" --arg list "$list" --arg now "$(LC_ALL=C git log -1 --format='%cd' --date=format:'%-d %B %Y' 2>/dev/null)" \
    --argjson back "$([ -f "$B/old" ] && echo true || echo false)" '{why:$why, n:$n, now:$now, back:$back, list:($list|split("\n")|map(select(.!="")))}'
}

keep() {   # everything an update touches goes into $B
  rm -rf "$B.new"; mkdir -p "$B.new/files"
  while read -r _ to; do
    [ -e "$(where "$to")" ] || continue
    mkdir -p "$(dirname "$B.new/files/$to")"; cp -a "$(where "$to")" "$B.new/files/$to"
  done < files.txt
  cp -a "$C/tay-shell/settings.json" "$B.new/" 2>/dev/null || true
  cp files.txt "$B.new/"; git rev-parse HEAD > "$B.new/old"; rm -rf "$B"; mv "$B.new" "$B"
}

merge() {   # source file, target: brings the changes since $old into the user's file
  local tmp; tmp=$(mktemp -d); mkdir -p "$(dirname "$2")"
  if [ ! -e "$2" ]; then cp "$1" "$2"
  elif ! cmp -s "$1" "$2"; then
    git show "$old:$1" > "$tmp/old" 2>/dev/null || : > "$tmp/old"
    if git merge-file -p "$2" "$tmp/old" "$1" > "$tmp/out" 2>/dev/null; then cmp -s "$tmp/out" "$2" || cat "$tmp/out" > "$2"
    else cp "$1" "$2.screentone-new"; echo "  Kept your ${2/#$HOME/\~}. The new version is next to it, ending in .screentone-new"; fi
  fi
  rm -rf "$tmp"
}

loaded() {   # true once the running desktop has taken the files that are there now
  command -v "$QS" >/dev/null && "$QS" -c tay ipc show >/dev/null 2>&1 || return 0
  local f=$C/quickshell/tay/shell.qml i; sleep 1
  for i in 1 2 3; do
    echo "// $(date +%s%N)" >> "$f"; sleep 3
    "$QS" -c tay log 2>/dev/null | grep -E 'Configuration Loaded|Failed to load' | tail -1 | grep -q Loaded && { hyprctl reload >/dev/null 2>&1 || true; return 0; }
  done
  return 1
}

restore() {
  while read -r _ to; do
    [ -e "$B/files/$to" ] || continue
    rm -rf "$(where "$to")"; cp -a "$B/files/$to" "$(where "$to")"
  done < "$B/files.txt"
  [ ! -e "$B/settings.json" ] || cp -a "$B/settings.json" "$C/tay-shell/settings.json"
  rm -f "$C/tay-shell/theme.json"
}

go() {
  [ -z "$(git status --porcelain)" ] || stop "You changed files in $PWD yourself. Commit or remove them first."
  GIT_TERMINAL_PROMPT=0 git fetch -q || stop "No connection to the update server."
  [ "$(git rev-list --count HEAD..@{u})" -gt 0 ] || stop "Screentone is up to date."
  git merge-base --is-ancestor HEAD @{u} || stop "This copy has commits of its own. Update it with git."
  old=$(git rev-parse HEAD); echo "New:"; git log --format='  %s' HEAD..@{u}; echo
  keep; git merge -q --ff-only @{u}; git rev-parse HEAD > "$B/new"
  mapfile -t missing < <(grep -vE '^(#|$)' packages.txt | while read -r p; do pacman -T "$p" 2>/dev/null || true; done)
  if [ ${#missing[@]} -gt 0 ]; then echo "Needs: ${missing[*]}"; sudo pacman -S --needed "${missing[@]}" || echo "  Not installed. Some new things will not work."; fi
  while read -r from to; do
    t=$(where "$to")
    case $from in
    quickshell/tay|claude) [ ! -e "$t" ] && [ "$from" = claude ] || { rm -rf "$t"; mkdir -p "$(dirname "$t")"; cp -r "$from" "$t"; } ;;   # programs: always the new ones
    *) while read -r f; do merge "$f" "$t${f#"$from"}"; done < <(git ls-files "$from") ;;
    esac
  done < files.txt
  mkdir -p "$HOME/.local/share/fonts/maerz"; cp fonts/*.ttf "$HOME/.local/share/fonts/maerz/"; pwd > "$C/tay-shell/source"; rm -f "$C/tay-shell/theme.json"
  if ! loaded; then
    echo "The new version does not start here. Going back."; restore; git reset -q --keep "$old"; rm -rf "$B"; loaded || true; exit 1
  fi
  git diff --quiet "$old" HEAD -- sddm boot login-boot.sh || { echo "The login or boot screen changed, too."; bash login-boot.sh || echo "  Not changed. Run login-boot.sh later."; }
  echo; echo "Done. Settings, System takes you back if you do not like it."
}

back() {
  [ -f "$B/old" ] || stop "There is no update to undo."
  [ "$(git rev-parse HEAD)" = "$(cat "$B/new")" ] && [ -z "$(git status --porcelain)" ] || stop "The files in $PWD changed since the update. Nothing was undone."
  restore; git reset -q --keep "$(cat "$B/old")"; rm -rf "$B"
  loaded || true; echo "Back to the version from $(LC_ALL=C git log -1 --format=%cd --date=format:'%-d %B %Y'). Settings are as they were before the update, too."
}
case ${1:-} in check|go|back) "$1" ;; *) sed -n 2,3p "$0" ;; esac
