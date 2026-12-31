#!/bin/sh
# Lists the apps that open each kind of file: kind<TAB>current<TAB>app;app;... With arguments: kind app, makes that app the default.
kinds='browser|x-scheme-handler/http x-scheme-handler/https text/html
pdf|application/pdf
text|text/plain text/markdown text/x-python text/x-csrc text/x-chdr text/x-c++src text/x-java application/x-shellscript application/json application/xml text/css text/x-lua text/x-log application/toml application/yaml text/csv
images|image/png image/jpeg image/gif image/webp image/bmp image/svg+xml image/avif image/tiff
video|video/mp4 video/x-matroska video/webm video/quicktime video/x-msvideo
music|audio/mpeg audio/flac audio/ogg audio/x-wav audio/mp4 audio/x-opus+ogg
archives|application/zip application/x-tar application/x-compressed-tar application/x-7z-compressed application/vnd.rar application/x-xz-compressed-tar application/x-zstd-compressed-tar
files|inode/directory
mail|x-scheme-handler/mailto
torrents|x-scheme-handler/magnet application/x-bittorrent'
if [ $# = 2 ]; then exec xdg-mime default "$2" $(echo "$kinds" | sed -n "s/^$1|//p"); fi
caches=$(ls /usr/share/applications/mimeinfo.cache /var/lib/flatpak/exports/share/applications/mimeinfo.cache "$HOME/.local/share/applications/mimeinfo.cache" 2>/dev/null)
echo "$kinds" | while IFS='|' read -r kind types; do
  first=${types%% *}
  printf '%s\t%s\t%s\n' "$kind" "$(xdg-mime query default "$first")" "$(awk -v t="$first=" 'index($0,t)==1{printf "%s", substr($0,length(t)+1)}' $caches | sed 's/kitty-open.desktop;//g')"
done
